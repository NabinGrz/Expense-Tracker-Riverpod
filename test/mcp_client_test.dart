import 'dart:convert';
import 'package:expense_tracker_flutter/features/chat/config/mcp_server_config.dart';
import 'package:expense_tracker_flutter/features/chat/services/mcp_client_service.dart';
import 'package:expense_tracker_flutter/features/chat/services/mcp_exceptions.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  group('McpServerConfig & URL Resolution Tests', () {
    test('Resolves base URL and endpoints correctly for cloud server', () {
      final cloudBase = McpServerConfig.resolveDefaultBaseUrl();
      expect(cloudBase, McpServerConfig.defaultCloudServerUrl);

      final cloudMcp = McpServerConfig.resolveDefaultMcpUrl();
      expect(cloudMcp, '${McpServerConfig.defaultCloudServerUrl}/mcp');

      final healthUrl = McpServerConfig.buildHealthUrl(
        'https://expense-tracker-mcp-szzu.onrender.com',
      );
      expect(healthUrl, 'https://expense-tracker-mcp-szzu.onrender.com/health');

      final normalizedBase = McpServerConfig.normalizeBaseUrl(
        'https://expense-tracker-mcp-szzu.onrender.com/mcp',
      );
      expect(normalizedBase, 'https://expense-tracker-mcp-szzu.onrender.com');
    });
  });

  group('McpClientService - Streamable HTTP MCP Protocol & Networking Tests', () {
    test(
      'Request construction includes Bearer token and protocol version headers',
      () async {
        late http.Request capturedRequest;

        final mockClient = MockClient((request) async {
          capturedRequest = request;
          return http.Response(
            jsonEncode({
              'jsonrpc': '2.0',
              'id': 1,
              'result': {
                'protocolVersion': '2024-11-05',
                'capabilities': {'tools': {}, 'resources': {}},
                'serverInfo': {
                  'name': 'expense-tracker-mcp',
                  'version': '2.0.0',
                },
              },
            }),
            200,
            headers: {
              'content-type': 'application/json',
              'mcp-session-id': 'sess-12345',
            },
          );
        });

        final mcpService = McpClientService(
          serverUrl: 'https://expense-tracker-mcp-szzu.onrender.com/mcp',
          apiKey: 'test-secret-token-xyz',
          client: mockClient,
        );

        final headers = mcpService.buildHeaders();
        expect(headers['Authorization'], 'Bearer test-secret-token-xyz');
        expect(headers['Content-Type'], 'application/json');
        expect(headers['Accept'], 'application/json, text/event-stream');
        expect(headers['mcp-protocol-version'], '2024-11-05');

        await mcpService.connect();

        expect(mcpService.isConnected, isTrue);
        expect(mcpService.sessionId, 'sess-12345');
        expect(
          capturedRequest.headers['Authorization'],
          'Bearer test-secret-token-xyz',
        );
        expect(capturedRequest.headers['mcp-protocol-version'], '2024-11-05');
        expect(
          capturedRequest.url.toString(),
          'https://expense-tracker-mcp-szzu.onrender.com/mcp',
        );
      },
    );

    test('Health Check GET /health sends proper auth and headers', () async {
      late http.Request capturedRequest;

      final mockClient = MockClient((request) async {
        capturedRequest = request;
        return http.Response(
          jsonEncode({
            'status': 'ok',
            'version': '1.0.0',
            'database': 'connected',
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final mcpService = McpClientService(
        serverUrl: 'http://10.0.2.2:8000/mcp',
        apiKey: 'secret-mcp-key',
        client: mockClient,
      );

      expect(mcpService.healthEndpointUrl, 'http://10.0.2.2:8000/health');

      final health = await mcpService.checkHealth();
      expect(health['status'], 'ok');
      expect(health['database'], 'connected');
      expect(capturedRequest.method, 'GET');
      expect(capturedRequest.url.toString(), 'http://10.0.2.2:8000/health');
      expect(capturedRequest.headers['Authorization'], 'Bearer secret-mcp-key');
    });

    test(
      'Handles HTTP 421 Misdirected Request / Invalid Host header with McpHostMisdirectedException',
      () async {
        final mockClient = MockClient((request) async {
          return http.Response(
            'Invalid Host header detected by DNS-rebinding protection',
            421,
          );
        });

        final mcpService = McpClientService(
          serverUrl: 'http://127.0.0.1:8000/mcp',
          client: mockClient,
        );

        expect(
          () => mcpService.connect(),
          throwsA(
            isA<McpHostMisdirectedException>().having(
              (e) => e.message,
              'message',
              contains('421'),
            ),
          ),
        );
      },
    );

    test('Handles 401 Unauthorized with McpAuthException', () async {
      final mockClient = MockClient((request) async {
        return http.Response('{"error": "Unauthorized"}', 401);
      });

      final mcpService = McpClientService(
        serverUrl: 'https://expense-tracker-mcp-szzu.onrender.com/mcp',
        apiKey: 'invalid-token',
        client: mockClient,
      );

      expect(() => mcpService.connect(), throwsA(isA<McpAuthException>()));
    });

    test('Handles 404 Not Found error with McpNotFoundException', () async {
      final mockClient = MockClient((request) async {
        return http.Response('Not Found', 404);
      });

      final mcpService = McpClientService(
        serverUrl: 'https://expense-tracker-mcp-szzu.onrender.com/wrong-path',
        client: mockClient,
      );

      expect(() => mcpService.connect(), throwsA(isA<McpNotFoundException>()));
    });

    test('Handles 429 Rate Limit error with McpRateLimitException', () async {
      final mockClient = MockClient((request) async {
        return http.Response('Too Many Requests', 429);
      });

      final mcpService = McpClientService(
        serverUrl: 'https://expense-tracker-mcp-szzu.onrender.com/mcp',
        client: mockClient,
      );

      expect(() => mcpService.connect(), throwsA(isA<McpRateLimitException>()));
    });

    test(
      'Retries transient 500/503 server errors with backoff and succeeds on next attempt',
      () async {
        int requestCount = 0;

        final mockClient = MockClient((request) async {
          requestCount++;
          if (requestCount == 1) {
            return http.Response('Server Starting Up', 503);
          }
          return http.Response(
            jsonEncode({
              'jsonrpc': '2.0',
              'id': 1,
              'result': {
                'protocolVersion': '2024-11-05',
                'capabilities': {},
                'serverInfo': {'name': 'expense-mcp', 'version': '1.0.0'},
              },
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        });

        final mcpService = McpClientService(
          serverUrl: 'http://127.0.0.1:8000/mcp',
          maxRetries: 2,
          client: mockClient,
        );

        await mcpService.connect();
        expect(mcpService.isConnected, isTrue);
        // 1 initial failed request + 1 successful retry + 1 initialized notification = 3
        expect(requestCount, 3);
      },
    );

    test(
      'Throws McpServerException if retries are exhausted on 500 error',
      () async {
        int requestCount = 0;

        final mockClient = MockClient((request) async {
          requestCount++;
          return http.Response('Internal Server Error', 500);
        });

        final mcpService = McpClientService(
          serverUrl: 'http://127.0.0.1:8000/mcp',
          maxRetries: 1,
          client: mockClient,
        );

        await expectLater(
          mcpService.connect(),
          throwsA(isA<McpServerException>()),
        );
        // initial try (1) + 1 retry (2) = 2 attempts
        expect(requestCount, 2);
      },
    );

    test('Parses direct JSON and SSE response format correctly', () {
      final mcpService = McpClientService();

      // Direct JSON
      const jsonBody =
          '{"jsonrpc": "2.0", "id": 1, "result": {"status": "ok"}}';
      final parsed = mcpService.parseResponseBody(jsonBody);
      expect(parsed['jsonrpc'], '2.0');
      expect(parsed['id'], 1);
      expect(parsed['result'], {'status': 'ok'});

      // SSE format
      const sseBody = '''
event: message
data: {"jsonrpc": "2.0", "id": 2, "result": {"tools": [{"name": "query_expenses"}]}}

''';
      final parsedSse = mcpService.parseResponseBody(sseBody);
      expect(parsedSse['jsonrpc'], '2.0');
      expect(parsedSse['id'], 2);
      expect(parsedSse['result']['tools'], [
        {'name': 'query_expenses'},
      ]);
    });

    test(
      'Calls MCP tools using JSON-RPC 2.0 format (get_expenses_by_date_range, add_expense, get_balance, get_expense_categories)',
      () async {
        final sentPayloads = <Map<String, dynamic>>[];

        final mockClient = MockClient((request) async {
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          sentPayloads.add(body);
          final method = body['method'];
          final id = body['id'];

          if (method == 'initialize') {
            return http.Response(
              jsonEncode({
                'jsonrpc': '2.0',
                'id': id,
                'result': {
                  'protocolVersion': '2024-11-05',
                  'capabilities': {},
                  'serverInfo': {'name': 'expense-mcp', 'version': '1.0.0'},
                },
              }),
              200,
              headers: {'content-type': 'application/json'},
            );
          } else if (method == 'notifications/initialized') {
            return http.Response('', 200);
          } else if (method == 'tools/call') {
            final toolName = body['params']['name'];
            if (toolName == 'get_expenses_by_date_range') {
              return http.Response(
                jsonEncode({
                  'jsonrpc': '2.0',
                  'id': id,
                  'result': {
                    'content': [
                      {
                        'type': 'text',
                        'text': jsonEncode([
                          {'name': 'Lunch', 'amount': 450, 'category': 'Food'},
                          {
                            'name': 'Bus',
                            'amount': 50,
                            'category': 'Transport',
                          },
                        ]),
                      },
                    ],
                  },
                }),
                200,
                headers: {'content-type': 'application/json'},
              );
            } else if (toolName == 'add_expense') {
              return http.Response(
                jsonEncode({
                  'jsonrpc': '2.0',
                  'id': id,
                  'result': {
                    'content': [
                      {
                        'type': 'text',
                        'text': jsonEncode({
                          'status': 'success',
                          'id': 'exp_999',
                        }),
                      },
                    ],
                  },
                }),
                200,
                headers: {'content-type': 'application/json'},
              );
            } else if (toolName == 'get_balance') {
              return http.Response(
                jsonEncode({
                  'jsonrpc': '2.0',
                  'id': id,
                  'result': {
                    'content': [
                      {
                        'type': 'text',
                        'text': jsonEncode({
                          'cash': 5000,
                          'bank': 35000,
                          'total': 40000,
                        }),
                      },
                    ],
                  },
                }),
                200,
                headers: {'content-type': 'application/json'},
              );
            } else if (toolName == 'get_expense_categories') {
              return http.Response(
                jsonEncode({
                  'jsonrpc': '2.0',
                  'id': id,
                  'result': {
                    'content': [
                      {
                        'type': 'text',
                        'text': jsonEncode([
                          'Food',
                          'Transport',
                          'Utilities',
                          'Rent',
                        ]),
                      },
                    ],
                  },
                }),
                200,
                headers: {'content-type': 'application/json'},
              );
            }
          }
          return http.Response('Not Found', 404);
        });

        final mcpService = McpClientService(
          serverUrl: 'http://10.0.2.2:8000/mcp',
          apiKey: 'token-123',
          client: mockClient,
        );

        await mcpService.connect();

        // 1. get_expenses_by_date_range
        final rangeExpenses = await mcpService.callTool(
          'get_expenses_by_date_range',
          {'start_date': '2026-08-01', 'end_date': '2026-08-31'},
        );
        expect(rangeExpenses, isA<List>());
        expect((rangeExpenses as List).length, 2);

        // Verify JSON-RPC structure sent to server
        final rangePayload = sentPayloads.firstWhere(
          (p) =>
              p['params'] != null &&
              p['params']['name'] == 'get_expenses_by_date_range',
        );
        expect(rangePayload['jsonrpc'], '2.0');
        expect(rangePayload['method'], 'tools/call');
        expect(rangePayload['params']['name'], 'get_expenses_by_date_range');
        expect(rangePayload['params']['arguments']['start_date'], '2026-08-01');
        expect(rangePayload['params']['arguments']['end_date'], '2026-08-31');

        // 2. add_expense
        final addResult = await mcpService.callTool('add_expense', {
          'title': 'Dinner',
          'amount': 850.0,
          'category': 'Food',
        });
        expect(addResult['status'], 'success');
        expect(addResult['id'], 'exp_999');

        final addPayload = sentPayloads.firstWhere(
          (p) => p['params'] != null && p['params']['name'] == 'add_expense',
        );
        expect(addPayload['params']['arguments']['name'], 'Dinner');
        expect(addPayload['params']['arguments']['amount'], 850);
        expect(addPayload['params']['arguments']['amount'], isA<int>());

        // 3. get_balance
        final balance = await mcpService.callTool('get_balance', {});
        expect(balance['cash'], 5000);
        expect(balance['bank'], 35000);

        // 4. get_expense_categories
        final categories = await mcpService.callTool(
          'get_expense_categories',
          {},
        );
        expect(categories, contains('Food'));
        expect(categories, contains('Transport'));
      },
    );
  });
}
