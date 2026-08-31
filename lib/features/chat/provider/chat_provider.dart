import 'package:flutter/foundation.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../config/mcp_server_config.dart';
import '../models/chat_message.dart';
import '../services/expense_ai_agent_service.dart';
import '../services/mcp_client_service.dart';
import '../services/mcp_exceptions.dart';

const String _geminiApiKeyPrefKey = 'gemini_api_key';
const String _geminiModelPrefKey = 'gemini_model_name';
const String _mcpApiKeyPrefKey = 'mcp_api_key';
const String _mcpServerUrlPrefKey = 'mcp_server_url';

const String _defaultApiKeyEnv = String.fromEnvironment('GEMINI_API_KEY');
const String _defaultModel = 'gemini-3.6-flash';

@immutable
class ChatState {
  final List<ChatMessage> messages;
  final bool isLoading;
  final String? currentStatus;
  final bool isMcpConnected;
  final String apiKey;
  final String selectedModel;
  final String mcpApiKey;
  final String mcpServerUrl;
  final String? errorMessage;

  const ChatState({
    this.messages = const [],
    this.isLoading = false,
    this.currentStatus,
    this.isMcpConnected = false,
    this.apiKey = _defaultApiKeyEnv,
    this.selectedModel = _defaultModel,
    this.mcpApiKey = McpServerConfig.envMcpApiKey,
    this.mcpServerUrl = '',
    this.errorMessage,
  });

  ChatState copyWith({
    List<ChatMessage>? messages,
    bool? isLoading,
    String? currentStatus,
    bool clearStatus = false,
    bool? isMcpConnected,
    String? apiKey,
    String? selectedModel,
    String? mcpApiKey,
    String? mcpServerUrl,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ChatState(
      messages: messages ?? this.messages,
      isLoading: isLoading ?? this.isLoading,
      currentStatus: clearStatus ? null : (currentStatus ?? this.currentStatus),
      isMcpConnected: isMcpConnected ?? this.isMcpConnected,
      apiKey: apiKey ?? this.apiKey,
      selectedModel: selectedModel ?? this.selectedModel,
      mcpApiKey: mcpApiKey ?? this.mcpApiKey,
      mcpServerUrl: mcpServerUrl ?? this.mcpServerUrl,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class ChatNotifier extends StateNotifier<ChatState> {
  final McpClientService mcpClient;
  ExpenseAiAgentService? _agentService;

  ChatNotifier({required this.mcpClient})
    : super(ChatState(mcpServerUrl: mcpClient.serverUrl)) {
    _init();
  }

  Future<void> _init() async {
    final prefs = await SharedPreferences.getInstance();
    final savedKey = prefs.getString(_geminiApiKeyPrefKey) ?? _defaultApiKeyEnv;
    var savedModel = prefs.getString(_geminiModelPrefKey) ?? _defaultModel;
    if (!ExpenseAiAgentService.fallbackModels.contains(savedModel)) {
      savedModel = _defaultModel;
      await prefs.setString(_geminiModelPrefKey, savedModel);
    }
    final savedMcpKey =
        prefs.getString(_mcpApiKeyPrefKey) ?? McpServerConfig.envMcpApiKey;
    final defaultUrl = McpServerConfig.resolveDefaultMcpUrl();
    final savedMcpUrl = prefs.getString(_mcpServerUrlPrefKey) ?? defaultUrl;

    mcpClient.updateConfig(apiKey: savedMcpKey, serverUrl: savedMcpUrl);

    state = state.copyWith(
      apiKey: savedKey,
      selectedModel: savedModel,
      mcpApiKey: savedMcpKey,
      mcpServerUrl: savedMcpUrl,
    );

    // Warm up Streamable-HTTP MCP connection in the background
    _warmUpMcp();
  }

  Future<void> _warmUpMcp() async {
    try {
      if (!mcpClient.isConnected) {
        await mcpClient.connect(
          onStatusUpdate: (status) {
            state = state.copyWith(currentStatus: status);
          },
        );
      }
      state = state.copyWith(isMcpConnected: true, clearStatus: true);
    } catch (e) {
      debugPrint('MCP Warm-up notice: $e');
      state = state.copyWith(isMcpConnected: false, clearStatus: true);
    }
  }

  Future<void> setApiKey(
    String key, {
    String? model,
    String? mcpApiKey,
    String? mcpServerUrl,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_geminiApiKeyPrefKey, key);
    if (model != null) {
      await prefs.setString(_geminiModelPrefKey, model);
    }
    if (mcpApiKey != null) {
      await prefs.setString(_mcpApiKeyPrefKey, mcpApiKey);
    }
    if (mcpServerUrl != null && mcpServerUrl.isNotEmpty) {
      await prefs.setString(_mcpServerUrlPrefKey, mcpServerUrl);
    }

    final newMcpKey = mcpApiKey ?? state.mcpApiKey;
    final newMcpUrl = (mcpServerUrl != null && mcpServerUrl.isNotEmpty)
        ? McpServerConfig.normalizeMcpUrl(mcpServerUrl)
        : state.mcpServerUrl;

    mcpClient.updateConfig(apiKey: newMcpKey, serverUrl: newMcpUrl);

    state = state.copyWith(
      apiKey: key,
      selectedModel: model ?? state.selectedModel,
      mcpApiKey: newMcpKey,
      mcpServerUrl: newMcpUrl,
    );
    _agentService =
        null; // Re-create agent with new configuration on next message
  }

  Future<void> reconnectMcp() async {
    state = state.copyWith(
      isLoading: true,
      currentStatus: 'Connecting to MCP server...',
    );
    try {
      mcpClient.close();
      await mcpClient.connect(
        onStatusUpdate: (status) {
          state = state.copyWith(currentStatus: status);
        },
      );
      state = state.copyWith(
        isLoading: false,
        isMcpConnected: true,
        clearStatus: true,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        isMcpConnected: false,
        errorMessage: 'Failed to connect to MCP server: $e',
        clearStatus: true,
      );
    }
  }

  Future<Map<String, dynamic>> checkMcpHealth() async {
    return await mcpClient.checkHealth();
  }

  void clearChat() {
    _agentService?.resetChat();
    state = state.copyWith(
      messages: const [],
      clearError: true,
      clearStatus: true,
    );
  }

  Future<void> sendMessage(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty || state.isLoading) return;

    if (state.apiKey.isEmpty) {
      final promptKeyMsg = ChatMessage(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        role: ChatRole.assistant,
        content:
            '⚠️ **Gemini API Key missing**\n\nPlease configure your Gemini API Key by tapping the settings icon on top.',
        timestamp: DateTime.now(),
        isError: true,
      );
      state = state.copyWith(messages: [...state.messages, promptKeyMsg]);
      return;
    }

    final userMsg = ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      role: ChatRole.user,
      content: trimmed,
      timestamp: DateTime.now(),
    );

    state = state.copyWith(
      messages: [...state.messages, userMsg],
      isLoading: true,
      currentStatus: 'Thinking...',
      clearError: true,
    );

    try {
      // Connect to MCP if not yet connected
      if (!mcpClient.isConnected) {
        state = state.copyWith(currentStatus: 'Connecting to MCP server...');
        await mcpClient.connect(
          onStatusUpdate: (status) {
            state = state.copyWith(currentStatus: status);
          },
        );
        state = state.copyWith(isMcpConnected: true);
      }

      // Initialize or get agent
      _agentService ??= ExpenseAiAgentService(
        mcpClient: mcpClient,
        apiKey: state.apiKey,
        modelName: state.selectedModel,
      );

      final assistantResponse = await _agentService!.processUserMessage(
        userQuery: trimmed,
        onStatusUpdate: (status) {
          state = state.copyWith(currentStatus: status);
        },
      );

      state = state.copyWith(
        messages: [...state.messages, assistantResponse],
        isLoading: false,
        clearStatus: true,
      );
    } catch (e) {
      debugPrint('Error in sendMessage: $e');
      final errorMsg = ChatMessage(
        id: (DateTime.now().millisecondsSinceEpoch + 1).toString(),
        role: ChatRole.assistant,
        content: '❌ **Error processing request**\n\n${_formatErrorMessage(e)}',
        timestamp: DateTime.now(),
        isError: true,
      );

      state = state.copyWith(
        messages: [...state.messages, errorMsg],
        isLoading: false,
        clearStatus: true,
        errorMessage: e.toString(),
      );
    }
  }

  String _formatErrorMessage(dynamic error) {
    if (error is McpAuthException) {
      return 'Unauthorized MCP Request (401). Please check your MCP API token in AI settings.';
    }
    if (error is McpHostMisdirectedException) {
      return 'HTTP 421 Misdirected Request / Invalid Host: The MCP server rejected the Host header for DNS rebinding protection. '
          'Please ensure the server URL host matches the target server host (e.g. 10.0.2.2:8000 on Android emulator or 127.0.0.1:8000 on iOS simulator).';
    }
    if (error is McpNotFoundException) {
      return 'MCP server endpoint not found (404). Please verify your server URL in settings.';
    }
    if (error is McpRateLimitException) {
      return 'Rate limit exceeded on MCP server (429). Please wait a moment and try again.';
    }
    if (error is McpTimeoutException) {
      return 'The MCP server request timed out. The server may be waking up, please retry.';
    }
    if (error is McpNetworkException) {
      return 'Network connection failed: Unable to connect to MCP server. Check your network or server configuration.';
    }

    final str = error.toString();
    if (str.contains('TimeoutException') || str.contains('timed out')) {
      return 'The MCP server or Gemini took too long to respond. The server may be waking up from cold sleep. Please retry in a moment.';
    }
    if (str.contains('API_KEY_INVALID') || str.contains('API key not valid')) {
      return 'Your Gemini API Key appears to be invalid or unauthorized. Please verify your key in settings.';
    }
    if (str.contains('Unauthorized: Invalid or missing MCP API key') ||
        str.contains('401')) {
      return 'Unauthorized MCP Request (401). Please check your MCP API key in settings.';
    }
    if (str.contains('421') || str.contains('Misdirected Request')) {
      return 'HTTP 421 Misdirected Request / Invalid Host: Check your server host header configuration.';
    }
    if (str.contains('SocketException') ||
        str.contains('Network is unreachable')) {
      return 'Network error: Please check your internet connection and try again.';
    }
    return str;
  }

  @override
  void dispose() {
    mcpClient.close();
    super.dispose();
  }
}

/// Global provider for MCP Client singleton
final mcpClientServiceProvider = Provider<McpClientService>((ref) {
  final client = McpClientService();
  ref.onDispose(() => client.close());
  return client;
});

/// StateNotifierProvider for Chat
final chatProvider = StateNotifierProvider<ChatNotifier, ChatState>((ref) {
  final mcp = ref.watch(mcpClientServiceProvider);
  return ChatNotifier(mcpClient: mcp);
});
