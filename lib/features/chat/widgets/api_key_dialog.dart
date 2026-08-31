import 'package:expense_tracker_flutter/constants/app_color.dart';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import '../config/mcp_server_config.dart';
import '../provider/chat_provider.dart';
import '../services/expense_ai_agent_service.dart';
import '../services/mcp_client_service.dart';

class ApiKeyDialog extends ConsumerStatefulWidget {
  const ApiKeyDialog({super.key});

  static Future<void> show(BuildContext context) {
    return showDialog(
      context: context,
      builder: (context) => const ApiKeyDialog(),
    );
  }

  @override
  ConsumerState<ApiKeyDialog> createState() => _ApiKeyDialogState();
}

class _ApiKeyDialogState extends ConsumerState<ApiKeyDialog> {
  late final TextEditingController _geminiKeyController;
  late final TextEditingController _mcpKeyController;
  late final TextEditingController _mcpUrlController;
  late String _selectedModel;
  bool _obscureGeminiKey = true;
  bool _obscureMcpKey = true;
  bool _showAdvancedMcp = false;
  bool _isTestingHealth = false;
  String? _healthStatusMessage;
  bool? _healthStatusSuccess;

  @override
  void initState() {
    super.initState();
    final chatState = ref.read(chatProvider);
    _geminiKeyController = TextEditingController(text: chatState.apiKey);
    _mcpKeyController = TextEditingController(text: chatState.mcpApiKey);
    _mcpUrlController = TextEditingController(text: chatState.mcpServerUrl);
    _selectedModel = chatState.selectedModel;
  }

  @override
  void dispose() {
    _geminiKeyController.dispose();
    _mcpKeyController.dispose();
    _mcpUrlController.dispose();
    super.dispose();
  }

  Future<void> _testHealth() async {
    setState(() {
      _isTestingHealth = true;
      _healthStatusMessage = null;
      _healthStatusSuccess = null;
    });

    try {
      final testClient = McpClientService(
        serverUrl: _mcpUrlController.text.trim(),
        apiKey: _mcpKeyController.text.trim(),
      );
      final healthRes = await testClient.checkHealth();
      testClient.close();

      if (mounted) {
        setState(() {
          _isTestingHealth = false;
          _healthStatusSuccess = true;
          _healthStatusMessage =
              'Server healthy: ${healthRes['status'] ?? 'OK'}';
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isTestingHealth = false;
          _healthStatusSuccess = false;
          _healthStatusMessage = e.toString();
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AlertDialog(
      backgroundColor: isDark ? AppColor.darkSurfaceCard : Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColor.primary.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.settings_suggest_rounded,
              color: AppColor.primary,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          const Text(
            'AI Assistant Settings',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Gemini Model',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.grey[300] : Colors.grey[800],
              ),
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: isDark
                    ? AppColor.darkBackground
                    : const Color(0xffF1F5F9),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isDark ? Colors.white12 : Colors.transparent,
                ),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  isExpanded: true,
                  value:
                      ExpenseAiAgentService.fallbackModels.contains(
                        _selectedModel,
                      )
                      ? _selectedModel
                      : ExpenseAiAgentService.fallbackModels.first,
                  dropdownColor: isDark
                      ? AppColor.darkSurfaceCard
                      : Colors.white,
                  items: ExpenseAiAgentService.fallbackModels.map((model) {
                    return DropdownMenuItem(
                      value: model,
                      child: Text(model, style: const TextStyle(fontSize: 13)),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) {
                      setState(() => _selectedModel = val);
                    }
                  },
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Google Gemini API Key',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.grey[300] : Colors.grey[800],
              ),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _geminiKeyController,
              obscureText: _obscureGeminiKey,
              style: const TextStyle(fontSize: 14),
              decoration: InputDecoration(
                hintText: 'AIzaSy...',
                labelText: 'Gemini API Key',
                filled: true,
                fillColor: isDark
                    ? AppColor.darkBackground
                    : const Color(0xffF1F5F9),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: AppColor.primary, width: 1.5),
                ),
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscureGeminiKey ? Icons.visibility_off : Icons.visibility,
                    size: 20,
                  ),
                  onPressed: () {
                    setState(() => _obscureGeminiKey = !_obscureGeminiKey);
                  },
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Get your key at aistudio.google.com',
              style: TextStyle(
                fontSize: 11,
                fontStyle: FontStyle.italic,
                color: AppColor.primary,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'MCP Server Bearer Token (Optional)',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.grey[300] : Colors.grey[800],
              ),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _mcpKeyController,
              obscureText: _obscureMcpKey,
              style: const TextStyle(fontSize: 14),
              decoration: InputDecoration(
                hintText: 'Bearer token or API Key',
                labelText: 'MCP API Key',
                filled: true,
                fillColor: isDark
                    ? AppColor.darkBackground
                    : const Color(0xffF1F5F9),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: AppColor.primary, width: 1.5),
                ),
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscureMcpKey ? Icons.visibility_off : Icons.visibility,
                    size: 20,
                  ),
                  onPressed: () {
                    setState(() => _obscureMcpKey = !_obscureMcpKey);
                  },
                ),
              ),
            ),
            const SizedBox(height: 8),
            GestureDetector(
              onTap: () => setState(() => _showAdvancedMcp = !_showAdvancedMcp),
              child: Row(
                children: [
                  Text(
                    _showAdvancedMcp
                        ? 'Hide Server Configuration'
                        : 'Advanced: Server URL & Presets',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: AppColor.primary,
                    ),
                  ),
                  Icon(
                    _showAdvancedMcp
                        ? Icons.arrow_drop_up
                        : Icons.arrow_drop_down,
                    color: AppColor.primary,
                    size: 18,
                  ),
                ],
              ),
            ),
            if (_showAdvancedMcp) ...[
              const SizedBox(height: 8),
              TextField(
                controller: _mcpUrlController,
                style: const TextStyle(fontSize: 13),
                decoration: InputDecoration(
                  labelText: 'MCP Server Endpoint',
                  hintText: 'http://10.0.2.2:8000/mcp',
                  filled: true,
                  fillColor: isDark
                      ? AppColor.darkBackground
                      : const Color(0xffF1F5F9),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: [
                  ActionChip(
                    label: const Text(
                      'Android (10.0.2.2)',
                      style: TextStyle(fontSize: 11),
                    ),
                    onPressed: () {
                      _mcpUrlController.text = 'http://10.0.2.2:8000/mcp';
                    },
                  ),
                  ActionChip(
                    label: const Text(
                      'iOS (127.0.0.1)',
                      style: TextStyle(fontSize: 11),
                    ),
                    onPressed: () {
                      _mcpUrlController.text = 'http://127.0.0.1:8000/mcp';
                    },
                  ),
                  ActionChip(
                    label: const Text(
                      'Cloud Server',
                      style: TextStyle(fontSize: 11),
                    ),
                    onPressed: () {
                      _mcpUrlController.text = McpServerConfig.buildMcpUrl(
                        McpServerConfig.defaultCloudServerUrl,
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: _isTestingHealth ? null : _testHealth,
                icon: _isTestingHealth
                    ? const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.health_and_safety_outlined, size: 16),
                label: Text(
                  _isTestingHealth
                      ? 'Checking Health...'
                      : 'Test Server Health (/health)',
                  style: const TextStyle(fontSize: 12),
                ),
              ),
              if (_healthStatusMessage != null) ...[
                const SizedBox(height: 6),
                Text(
                  _healthStatusMessage!,
                  style: TextStyle(
                    fontSize: 11,
                    color: _healthStatusSuccess == true
                        ? Colors.green
                        : Colors.redAccent,
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(
            'Cancel',
            style: TextStyle(
              color: isDark ? Colors.grey[400] : Colors.grey[600],
            ),
          ),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColor.primary,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          ),
          onPressed: () {
            ref
                .read(chatProvider.notifier)
                .setApiKey(
                  _geminiKeyController.text.trim(),
                  model: _selectedModel,
                  mcpApiKey: _mcpKeyController.text.trim(),
                  mcpServerUrl: _mcpUrlController.text.trim(),
                );
            Navigator.pop(context);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('AI Assistant configuration updated.'),
                behavior: SnackBarBehavior.floating,
              ),
            );
          },
          child: const Text('Save Settings'),
        ),
      ],
    );
  }
}
