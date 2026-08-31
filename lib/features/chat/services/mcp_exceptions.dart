/// Base exception for all Model Context Protocol (MCP) related operations.
class McpException implements Exception {
  final String message;
  final int? statusCode;
  final dynamic details;

  const McpException(this.message, {this.statusCode, this.details});

  @override
  String toString() => message;
}

/// Thrown when MCP server returns 401 Unauthorized (missing or invalid API key).
class McpAuthException extends McpException {
  const McpAuthException([
    super.message =
        'Unauthorized (401): Invalid or missing MCP API key. Please check your MCP token configuration.',
    dynamic details,
  ]) : super(statusCode: 401, details: details);
}

/// Thrown when MCP server returns 421 Misdirected Request (DNS rebinding / invalid Host header).
class McpHostMisdirectedException extends McpException {
  const McpHostMisdirectedException([
    super.message =
        'Misdirected Request (421): Invalid Host header detected by MCP server DNS-rebinding protection. '
        'Ensure the client request Host header and target server URL match (e.g. 10.0.2.2:8000 for Android emulator, '
        '127.0.0.1:8000 for iOS simulator, or your LAN IP).',
    dynamic details,
  ]) : super(statusCode: 421, details: details);
}

/// Thrown when MCP server endpoint is not found (404).
class McpNotFoundException extends McpException {
  const McpNotFoundException([
    super.message =
        'MCP Endpoint Not Found (404). Please verify your server URL and endpoint path.',
    dynamic details,
  ]) : super(statusCode: 404, details: details);
}

/// Thrown when rate limit is exceeded on the MCP server (429).
class McpRateLimitException extends McpException {
  const McpRateLimitException([
    super.message =
        'Rate limit exceeded on MCP server (429). Please wait a moment and retry.',
    dynamic details,
  ]) : super(statusCode: 429, details: details);
}

/// Thrown when MCP server returns a 5xx Server Error.
class McpServerException extends McpException {
  const McpServerException(
    super.message, {
    super.statusCode = 500,
    super.details,
  });
}

/// Thrown when network connection fails (SocketException, DNS resolution failure, etc.).
class McpNetworkException extends McpException {
  const McpNetworkException(super.message, {super.details});
}

/// Thrown when an MCP request times out.
class McpTimeoutException extends McpException {
  const McpTimeoutException(super.message, {super.details});
}

/// Thrown when the server returns a JSON-RPC 2.0 level error payload.
class McpRpcException extends McpException {
  final int code;

  const McpRpcException({
    required this.code,
    required String message,
    dynamic details,
  }) : super('JSON-RPC Error ($code): $message', details: details);
}
