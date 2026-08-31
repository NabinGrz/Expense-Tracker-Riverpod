import 'package:flutter/foundation.dart';

/// Configuration manager for the Streamable HTTP MCP Server.
///
/// Handles environment variables, build flavors, platform-specific default hostnames
/// (Android Emulator 10.0.2.2 vs iOS Simulator 127.0.0.1 vs LAN/Production),
/// and resolves endpoints for `/mcp` and `/health`.
class McpServerConfig {
  /// Default deployed production/cloud server URL
  static const String defaultCloudServerUrl =
      'https://expense-tracker-mcp-szzu.onrender.com';

  /// Android emulator loopback host
  static const String androidEmulatorHost = 'http://10.0.2.2:8000';

  /// iOS simulator & desktop local host
  static const String iosSimulatorHost = 'http://127.0.0.1:8000';

  /// Build-time environment variable values
  static const String envBaseUrl = String.fromEnvironment('BASE_URL');
  static const String envMcpServerUrl = String.fromEnvironment(
    'MCP_SERVER_URL',
  );
  static const String envMcpApiKey = String.fromEnvironment('MCP_API_KEY');
  static const String envFlavor = String.fromEnvironment(
    'FLAVOR',
    defaultValue: 'dev',
  );

  /// Resolves the default base URL based on build flavor, environment variables,
  /// and defaults directly to the cloud server endpoint.
  static String resolveDefaultBaseUrl({
    TargetPlatform? platform,
    bool isProduction = false,
  }) {
    // 1. Check explicit BASE_URL from environment
    if (envBaseUrl.isNotEmpty) {
      return normalizeBaseUrl(envBaseUrl);
    }

    // 2. Check explicit MCP_SERVER_URL from environment
    if (envMcpServerUrl.isNotEmpty) {
      return extractBaseUrl(envMcpServerUrl);
    }

    // 3. Default directly to deployed Cloud Server endpoint
    return defaultCloudServerUrl;
  }

  /// Resolves the default MCP endpoint URL (ending with /mcp).
  static String resolveDefaultMcpUrl({
    TargetPlatform? platform,
    bool isProduction = false,
  }) {
    if (envMcpServerUrl.isNotEmpty) {
      return normalizeMcpUrl(envMcpServerUrl);
    }
    final base = resolveDefaultBaseUrl(
      platform: platform,
      isProduction: isProduction,
    );
    return buildMcpUrl(base);
  }

  /// Normalizes a base URL by stripping trailing slashes and `/mcp` suffix.
  static String normalizeBaseUrl(String url) {
    var trimmed = url.trim();
    if (trimmed.isEmpty) return iosSimulatorHost;

    if (!trimmed.startsWith('http://') && !trimmed.startsWith('https://')) {
      trimmed = 'http://$trimmed';
    }

    // Remove trailing slashes
    while (trimmed.endsWith('/')) {
      trimmed = trimmed.substring(0, trimmed.length - 1);
    }

    // If it ends with /mcp or /health, strip it to get the base URL
    if (trimmed.endsWith('/mcp')) {
      trimmed = trimmed.substring(0, trimmed.length - 4);
    } else if (trimmed.endsWith('/health')) {
      trimmed = trimmed.substring(0, trimmed.length - 7);
    }

    return trimmed;
  }

  /// Extracts the base URL from any URL (base or endpoint).
  static String extractBaseUrl(String inputUrl) => normalizeBaseUrl(inputUrl);

  /// Normalizes an MCP endpoint URL, ensuring it ends with `/mcp`.
  static String normalizeMcpUrl(String url) {
    final base = normalizeBaseUrl(url);
    return '$base/mcp';
  }

  /// Normalizes a Health check endpoint URL, ensuring it ends with `/health`.
  static String normalizeHealthUrl(String url) {
    final base = normalizeBaseUrl(url);
    return '$base/health';
  }

  /// Builds the MCP endpoint URL from a base URL.
  static String buildMcpUrl(String baseUrl) => normalizeMcpUrl(baseUrl);

  /// Builds the Health check endpoint URL from a base URL.
  static String buildHealthUrl(String baseUrl) => normalizeHealthUrl(baseUrl);
}
