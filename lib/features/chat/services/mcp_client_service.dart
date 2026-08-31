import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../config/mcp_server_config.dart';
import 'mcp_exceptions.dart';

/// Streamable-HTTP MCP Client that communicates with the remote MCP Server
/// over JSON-RPC 2.0 and Streamable HTTP POST.
class McpClientService {
  String serverUrl;
  String? apiKey;
  String protocolVersion;
  final int maxRetries;

  final http.Client? _customHttpClient;
  http.Client? _internalHttpClient;

  String? _sessionId;
  int _requestIdCounter = 0;
  bool _isConnected = false;

  McpClientService({
    String? serverUrl,
    String? apiKey,
    this.protocolVersion = '2024-11-05',
    this.maxRetries = 2,
    http.Client? client,
  }) : serverUrl = serverUrl ?? McpServerConfig.resolveDefaultMcpUrl(),
       apiKey = apiKey ?? McpServerConfig.envMcpApiKey,
       _customHttpClient = client;

  bool get isConnected => _isConnected;
  String? get sessionId => _sessionId;

  /// Returns the base URL of the MCP server (e.g., http://10.0.2.2:8000).
  String get baseUrl => McpServerConfig.extractBaseUrl(serverUrl);

  /// Returns the normalized `/mcp` endpoint URL.
  String get mcpEndpointUrl => McpServerConfig.buildMcpUrl(baseUrl);

  /// Returns the normalized `/health` check endpoint URL.
  String get healthEndpointUrl => McpServerConfig.buildHealthUrl(baseUrl);

  http.Client get _client =>
      _customHttpClient ?? (_internalHttpClient ??= http.Client());

  /// Updates runtime configuration for server URL, API key, and protocol version.
  void updateConfig({
    String? serverUrl,
    String? apiKey,
    String? protocolVersion,
  }) {
    if (serverUrl != null && serverUrl.isNotEmpty) {
      this.serverUrl = McpServerConfig.normalizeMcpUrl(serverUrl);
    }
    if (apiKey != null) {
      this.apiKey = apiKey;
    }
    if (protocolVersion != null && protocolVersion.isNotEmpty) {
      this.protocolVersion = protocolVersion;
    }
  }

  /// Builds standard headers for MCP Streamable-HTTP requests.
  @visibleForTesting
  Map<String, String> buildHeaders({bool includeProtocolVersion = true}) {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json, text/event-stream',
    };

    if (includeProtocolVersion && protocolVersion.isNotEmpty) {
      headers['mcp-protocol-version'] = protocolVersion;
    }

    final token = apiKey ?? McpServerConfig.envMcpApiKey;
    if (token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }

    if (_sessionId != null && _sessionId!.isNotEmpty) {
      headers['mcp-session-id'] = _sessionId!;
    }

    return headers;
  }

  /// Checks the health status of the MCP server via `GET /health`.
  Future<Map<String, dynamic>> checkHealth({
    Duration timeout = const Duration(seconds: 10),
  }) async {
    final uri = Uri.parse(healthEndpointUrl);
    final headers = buildHeaders(includeProtocolVersion: false);

    try {
      final response = await _client
          .get(uri, headers: headers)
          .timeout(
            timeout,
            onTimeout: () {
              throw McpTimeoutException(
                'Health check timed out contacting $healthEndpointUrl',
              );
            },
          );

      _handleHttpStatusErrors(response.statusCode, response.body, uri: uri);

      final trimmed = response.body.trim();
      if (trimmed.isEmpty) {
        return {'status': 'healthy', 'statusCode': response.statusCode};
      }

      try {
        final decoded = jsonDecode(trimmed);
        if (decoded is Map<String, dynamic>) {
          return decoded;
        }
        return {'status': 'healthy', 'data': decoded};
      } catch (_) {
        return {'status': 'healthy', 'body': trimmed};
      }
    } on SocketException catch (e) {
      throw McpNetworkException(
        'Unable to reach MCP server at $healthEndpointUrl: ${e.message}',
        details: e,
      );
    } on http.ClientException catch (e) {
      throw McpNetworkException(
        'HTTP client failure checking health at $healthEndpointUrl: ${e.message}',
        details: e,
      );
    }
  }

  /// Establishes the streamable-HTTP connection and performs MCP handshake.
  Future<void> connect({
    void Function(String status)? onStatusUpdate,
    Duration timeout = const Duration(seconds: 45),
  }) async {
    if (isConnected) return;

    onStatusUpdate?.call('Connecting to secure MCP server...');

    try {
      // 1. Send initialize request
      onStatusUpdate?.call('Initializing MCP protocol handshake...');
      final initResponse = await _sendJsonRpcRequest('initialize', {
        'protocolVersion': protocolVersion,
        'capabilities': {},
        'clientInfo': {'name': 'flutter-expense-tracker', 'version': '1.0.0'},
      }, timeout: timeout);

      final result = initResponse['result'];
      if (result is Map<String, dynamic>) {
        if (result['protocolVersion'] is String) {
          protocolVersion = result['protocolVersion'] as String;
        }
      }

      // 2. Send initialized notification (fire-and-forget)
      onStatusUpdate?.call('Finalizing MCP initialization...');
      await _sendNotification('notifications/initialized', {});

      _isConnected = true;
      onStatusUpdate?.call('MCP Server connected and ready.');
    } catch (e) {
      _isConnected = false;
      rethrow;
    }
  }

  /// Sends a JSON-RPC 2.0 Request over HTTP POST and awaits response.
  /// Includes automatic retry logic for transient 5xx or network errors.
  Future<Map<String, dynamic>> _sendJsonRpcRequest(
    String method,
    Map<String, dynamic> params, {
    Duration timeout = const Duration(seconds: 30),
  }) async {
    final id = ++_requestIdCounter;
    final payload = {
      'jsonrpc': '2.0',
      'id': id,
      'method': method,
      'params': params,
    };

    final body = jsonEncode(payload);
    final uri = Uri.parse(mcpEndpointUrl);
    final headers = buildHeaders();

    int attempts = 0;
    while (true) {
      attempts++;
      try {
        final response = await _client
            .post(uri, headers: headers, body: body)
            .timeout(
              timeout,
              onTimeout: () {
                throw McpTimeoutException(
                  'MCP request timed out ($method). The server may be waking up, please retry.',
                );
              },
            );

        // Track session ID if returned by server
        final returnedSessionId =
            response.headers['mcp-session-id'] ??
            response.headers['x-session-id'];
        if (returnedSessionId != null && returnedSessionId.isNotEmpty) {
          _sessionId = returnedSessionId;
        }

        _handleHttpStatusErrors(response.statusCode, response.body, uri: uri);

        final parsedResponse = parseResponseBody(response.body);

        if (parsedResponse.containsKey('error')) {
          final err = parsedResponse['error'];
          if (err is Map<String, dynamic>) {
            final code = err['code'] is int ? err['code'] as int : -32000;
            final msg = err['message']?.toString() ?? 'Unknown RPC error';
            throw McpRpcException(
              code: code,
              message: msg,
              details: err['data'],
            );
          }
          throw McpRpcException(code: -32000, message: err.toString());
        }

        return parsedResponse;
      } on SocketException catch (e) {
        if (attempts <= maxRetries) {
          await Future.delayed(Duration(milliseconds: 300 * attempts));
          continue;
        }
        throw McpNetworkException(
          'Network connection failed connecting to $uri: ${e.message}',
          details: e,
        );
      } on http.ClientException catch (e) {
        if (attempts <= maxRetries) {
          await Future.delayed(Duration(milliseconds: 300 * attempts));
          continue;
        }
        throw McpNetworkException(
          'HTTP connection error ($uri): ${e.message}',
          details: e,
        );
      } on McpServerException {
        if (attempts <= maxRetries) {
          await Future.delayed(Duration(milliseconds: 500 * attempts));
          continue;
        }
        rethrow;
      }
    }
  }

  /// Sends a JSON-RPC 2.0 Notification (no id, fire-and-forget).
  Future<void> _sendNotification(
    String method,
    Map<String, dynamic> params,
  ) async {
    final payload = {'jsonrpc': '2.0', 'method': method, 'params': params};

    final body = jsonEncode(payload);
    final uri = Uri.parse(mcpEndpointUrl);
    final headers = buildHeaders();

    try {
      final response = await _client.post(uri, headers: headers, body: body);

      final returnedSessionId =
          response.headers['mcp-session-id'] ??
          response.headers['x-session-id'];
      if (returnedSessionId != null && returnedSessionId.isNotEmpty) {
        _sessionId = returnedSessionId;
      }
    } catch (e) {
      debugPrint('Notice: MCP notification ($method) send failure: $e');
    }
  }

  /// Handles HTTP status code errors and maps them to clean typed exceptions.
  void _handleHttpStatusErrors(int statusCode, String body, {Uri? uri}) {
    if (statusCode >= 200 && statusCode < 300) {
      return;
    }

    final effectiveUrl = uri?.toString() ?? serverUrl;

    if (statusCode == 401) {
      throw McpAuthException(
        'Unauthorized (401): Invalid or missing MCP API key. Please check your MCP token configuration.',
        body,
      );
    } else if (statusCode == 421) {
      throw McpHostMisdirectedException(
        'Misdirected Request (421): Invalid Host header detected by MCP server DNS-rebinding protection.\n'
        'Ensure the client request Host header and target server URL match (e.g., 10.0.2.2:8000 for Android emulator, '
        '127.0.0.1:8000 for iOS simulator, or your LAN IP).\nServer URL: $effectiveUrl',
        body,
      );
    } else if (statusCode == 404) {
      throw McpNotFoundException(
        'MCP server endpoint not found (404). Please verify the server URL: $effectiveUrl',
        body,
      );
    } else if (statusCode == 429) {
      throw McpRateLimitException(
        'Rate limit exceeded on MCP server (429). Please wait a moment and try again.',
        body,
      );
    } else if (statusCode >= 500) {
      final message = body.trim().isNotEmpty
          ? body.trim()
          : 'Internal Server Error';
      throw McpServerException(
        'MCP server error ($statusCode): $message. The server may be starting up.',
        statusCode: statusCode,
        details: body,
      );
    } else {
      throw McpException(
        'HTTP Error ($statusCode): $body',
        statusCode: statusCode,
        details: body,
      );
    }
  }

  /// Parses both standard JSON and SSE-formatted responses into a JSON-RPC Map.
  @visibleForTesting
  Map<String, dynamic> parseResponseBody(String body) {
    final trimmed = body.trim();
    if (trimmed.isEmpty) {
      throw const FormatException(
        'Empty response body received from MCP server',
      );
    }

    // 1. Attempt direct JSON parsing
    if (trimmed.startsWith('{') || trimmed.startsWith('[')) {
      try {
        final decoded = jsonDecode(trimmed);
        if (decoded is Map<String, dynamic>) {
          return decoded;
        }
      } catch (_) {
        // Fall back to SSE line parsing
      }
    }

    // 2. Parse SSE format (e.g. data: {...})
    final lines = const LineSplitter().convert(trimmed);
    for (final line in lines) {
      final l = line.trim();
      if (l.startsWith('data:')) {
        final dataContent = l.substring(5).trim();
        if (dataContent.isNotEmpty && dataContent != '[DONE]') {
          try {
            final decoded = jsonDecode(dataContent);
            if (decoded is Map<String, dynamic>) {
              return decoded;
            }
          } catch (_) {}
        }
      }
    }

    // 3. Fallback attempt for embedded JSON
    final jsonMatch = RegExp(r'\{[\s\S]*\}').firstMatch(trimmed);
    if (jsonMatch != null) {
      try {
        final decoded = jsonDecode(jsonMatch.group(0)!);
        if (decoded is Map<String, dynamic>) {
          return decoded;
        }
      } catch (_) {}
    }

    throw FormatException('Unable to parse JSON-RPC response from body: $body');
  }

  /// Lists available tools on the MCP server.
  Future<List<Map<String, dynamic>>> listTools() async {
    if (!isConnected) {
      await connect();
    }
    final res = await _sendJsonRpcRequest('tools/list', {});
    final result = res['result'];
    if (result is Map<String, dynamic> && result['tools'] is List) {
      return (result['tools'] as List).cast<Map<String, dynamic>>();
    }
    return [];
  }

  /// Calls a tool on the MCP server using standard JSON-RPC 2.0 format:
  /// POST /mcp with `{"jsonrpc": "2.0", "id": N, "method": "tools/call", "params": {"name": ..., "arguments": ...}}`
  Future<dynamic> callTool(String name, Map<String, dynamic> arguments) async {
    if (!isConnected) {
      await connect();
    }

    final sanitizedArgs = sanitizeToolArguments(name, arguments);

    final res = await _sendJsonRpcRequest('tools/call', {
      'name': name,
      'arguments': sanitizedArgs,
    });

    final result = res['result'];
    if (result is Map<String, dynamic>) {
      // Check if structuredContent is present
      if (result.containsKey('structuredContent')) {
        return result['structuredContent'];
      }
      // Check for content array
      if (result['content'] is List && (result['content'] as List).isNotEmpty) {
        final firstItem = result['content'][0];
        if (firstItem is Map && firstItem.containsKey('text')) {
          final text = firstItem['text'];
          try {
            return jsonDecode(text);
          } catch (_) {
            return text;
          }
        }
      }
      return result;
    }
    return result;
  }

  /// Sanitizes tool arguments matching backend parameter requirements.
  @visibleForTesting
  Map<String, dynamic> sanitizeToolArguments(
    String name,
    Map<String, dynamic> arguments,
  ) {
    final Map<String, dynamic> sanitized = Map.from(arguments);

    if (name == 'add_expense') {
      if (sanitized.containsKey('title') && !sanitized.containsKey('name')) {
        sanitized['name'] = sanitized['title'];
      }
      final rawAmount = sanitized['amount'];
      if (rawAmount is num) {
        sanitized['amount'] = rawAmount.round();
      } else if (rawAmount is String) {
        final parsedInt = int.tryParse(rawAmount);
        if (parsedInt != null) {
          sanitized['amount'] = parsedInt;
        } else {
          final parsedDouble = double.tryParse(rawAmount);
          if (parsedDouble != null) {
            sanitized['amount'] = parsedDouble.round();
          } else {
            sanitized['amount'] = 0;
          }
        }
      }

      final amount = sanitized['amount'];
      if (amount is! int || amount <= 0) {
        throw ArgumentError(
          'Expense amount must be a positive integer whole number',
        );
      }
    }

    return sanitized;
  }

  /// Reads a resource from the MCP server.
  Future<String?> readResource(String uri) async {
    if (!isConnected) {
      await connect();
    }
    final res = await _sendJsonRpcRequest('resources/read', {'uri': uri});
    final result = res['result'];
    if (result is Map<String, dynamic> && result['contents'] is List) {
      final contents = result['contents'] as List;
      if (contents.isNotEmpty && contents[0] is Map) {
        return contents[0]['text'] as String?;
      }
    }
    return null;
  }

  /// Closes the connection and resets all state.
  void close() {
    _customHttpClient?.close();
    _internalHttpClient?.close();
    _internalHttpClient = null;
    _isConnected = false;
    _sessionId = null;
  }
}
