import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

import '../models/chat_message.dart';
import 'mcp_client_service.dart';

/// Service that coordinates Gemini AI with the remote MCP Server tools
/// using direct REST calls to ensure full compatibility with thought_signatures in Gemini 3.x models.
class ExpenseAiAgentService {
  final McpClientService mcpClient;
  final String apiKey;
  String modelName;

  ExpenseAiAgentService({
    required this.mcpClient,
    required this.apiKey,
    this.modelName = 'gemini-3.6-flash',
  });

  String? _knownCategories;
  final List<Map<String, dynamic>> _conversationHistory = [];

  static const List<String> fallbackModels = [
    'gemini-3.6-flash',
    'gemini-2.0-flash',
    'gemini-1.5-flash',
    'gemini-1.5-pro',
    'gemini-3.1-flash-lite',
  ];

  /// Defines Gemini tool declarations matching the deployed Streamable-HTTP MCP server tools.
  List<Map<String, dynamic>> _getToolDeclarations() {
    return [
      {
        'function_declarations': [
          {
            'name': 'query_expenses',
            'description':
                'Advanced querying, filtering, sorting, searching, and grouped analysis of expense transactions from Firestore. Prefer this tool for flexible spending inquiries, category/item breakdowns, rankings, and spending trends.',
            'parameters': {
              'type': 'OBJECT',
              'properties': {
                'start_date': {
                  'type': 'STRING',
                  'description':
                      'Start date in inclusive ISO format (YYYY-MM-DD).',
                },
                'end_date': {
                  'type': 'STRING',
                  'description':
                      'End date in inclusive ISO format (YYYY-MM-DD).',
                },
                'category': {
                  'type': 'STRING',
                  'description':
                      'Filter by specific expense category name (e.g. Food, Groceries, Rent, Bike).',
                },
                'search': {
                  'type': 'STRING',
                  'description':
                      'Keyword search string matching expense name or notes.',
                },
                'is_cash': {
                  'type': 'BOOLEAN',
                  'description':
                      'Filter by payment method: true for cash, false for digital/card.',
                },
                'min_amount': {
                  'type': 'INTEGER',
                  'description': 'Minimum expense amount filter.',
                },
                'max_amount': {
                  'type': 'INTEGER',
                  'description': 'Maximum expense amount filter.',
                },
                'group_by': {
                  'type': 'STRING',
                  'description':
                      'Dimension to aggregate/group expenses by: "none", "category", "name", "day", "month", "is_cash".',
                },
                'sort_by': {
                  'type': 'STRING',
                  'description':
                      'Field to sort transactions by: "date", "amount", "name", "category".',
                },
                'sort_order': {
                  'type': 'STRING',
                  'description':
                      'Sorting order: "asc" or "desc" (default is "desc").',
                },
                'limit': {
                  'type': 'INTEGER',
                  'description':
                      'Maximum number of transactions or groups to retrieve.',
                },
                'offset': {
                  'type': 'INTEGER',
                  'description': 'Pagination offset.',
                },
                'group_limit': {
                  'type': 'INTEGER',
                  'description':
                      'Max items inside each group when group_by is applied.',
                },
                'include_transactions': {
                  'type': 'BOOLEAN',
                  'description':
                      'Whether to include individual transactions inside grouped summaries.',
                },
              },
            },
          },
          {
            'name': 'query_upcoming_expenses',
            'description':
                'Query, search, and filter planned and upcoming expenses from Firestore. Note: upcoming records use "name" and "createdAt" fields (not "title" or "date").',
            'parameters': {
              'type': 'OBJECT',
              'properties': {
                'start_date': {
                  'type': 'STRING',
                  'description': 'Start date in ISO format (YYYY-MM-DD).',
                },
                'end_date': {
                  'type': 'STRING',
                  'description': 'End date in ISO format (YYYY-MM-DD).',
                },
                'category': {
                  'type': 'STRING',
                  'description': 'Filter by category name.',
                },
                'search': {
                  'type': 'STRING',
                  'description':
                      'Search keyword matching note or upcoming expense name.',
                },
                'min_amount': {
                  'type': 'INTEGER',
                  'description': 'Minimum amount filter.',
                },
                'max_amount': {
                  'type': 'INTEGER',
                  'description': 'Maximum amount filter.',
                },
                'limit': {
                  'type': 'INTEGER',
                  'description': 'Maximum records to retrieve.',
                },
                'offset': {
                  'type': 'INTEGER',
                  'description': 'Pagination offset.',
                },
              },
            },
          },
          {
            'name': 'get_financial_overview',
            'description':
                'Fetch a complete financial snapshot of the user: cash balance, bank balance, total savings, and total pending upcoming expenses.',
            'parameters': {'type': 'OBJECT', 'properties': {}},
          },
          {
            'name': 'get_balance',
            'description':
                'Fetch current balance (cash and bank) and available funds overview.',
            'parameters': {'type': 'OBJECT', 'properties': {}},
          },
          {
            'name': 'get_savings_overview',
            'description':
                'Fetch total savings balance and progress across active savings goals (target amount, current deposited amount, and completion status).',
            'parameters': {
              'type': 'OBJECT',
              'properties': {
                'category': {
                  'type': 'STRING',
                  'description':
                      'Optional category filter for savings goals (e.g. Gadget, Travel, Emergency, Home, Vehicle, Education).',
                },
                'include_goals': {
                  'type': 'BOOLEAN',
                  'description':
                      'Whether to return a detailed list and progress breakdown for each savings goal.',
                },
              },
            },
          },
          {
            'name': 'get_expense_categories',
            'description':
                'Fetch the list of all available expense categories in the system.',
            'parameters': {
              'type': 'OBJECT',
              'properties': {
                'limit': {
                  'type': 'INTEGER',
                  'description': 'Maximum number of categories to retrieve.',
                },
              },
            },
          },
          {
            'name': 'get_expense_preferences',
            'description':
                'Fetch user settings and configurations: Nepali billing cycle start/end days, category budget limits, default payment method, and excluded categories/expense IDs.',
            'parameters': {'type': 'OBJECT', 'properties': {}},
          },
          {
            'name': 'get_expenses_by_date_range',
            'description':
                'Fetch list of expenses within an inclusive ISO date range (YYYY-MM-DD), optionally filtered by category and limited to a count.',
            'parameters': {
              'type': 'OBJECT',
              'properties': {
                'start_date': {
                  'type': 'STRING',
                  'description': 'Start date in YYYY-MM-DD format (inclusive).',
                },
                'end_date': {
                  'type': 'STRING',
                  'description': 'End date in YYYY-MM-DD format (inclusive).',
                },
                'category': {
                  'type': 'STRING',
                  'description':
                      'Optional category name filter (e.g. Food, Groceries, Rent, Bike).',
                },
                'limit': {
                  'type': 'INTEGER',
                  'description':
                      'Max number of expenses to retrieve (default 50).',
                },
              },
              'required': ['start_date', 'end_date'],
            },
          },
          {
            'name': 'get_total_expense_by_date_range',
            'description':
                'Calculate the total amount spent within an inclusive ISO date range (YYYY-MM-DD), optionally filtered by category.',
            'parameters': {
              'type': 'OBJECT',
              'properties': {
                'start_date': {
                  'type': 'STRING',
                  'description': 'Start date in YYYY-MM-DD format.',
                },
                'end_date': {
                  'type': 'STRING',
                  'description': 'End date in YYYY-MM-DD format.',
                },
                'category': {
                  'type': 'STRING',
                  'description': 'Optional category name filter.',
                },
              },
              'required': ['start_date', 'end_date'],
            },
          },
          {
            'name': 'get_monthly_summary',
            'description':
                'Calculate total expenditure, transaction count, and category-wise spending breakdown for a specific calendar month and year.',
            'parameters': {
              'type': 'OBJECT',
              'properties': {
                'year': {
                  'type': 'INTEGER',
                  'description': '4-digit calendar year (e.g., 2026).',
                },
                'month': {
                  'type': 'INTEGER',
                  'description':
                      'Month number from 1 (January) to 12 (December).',
                },
              },
              'required': ['year', 'month'],
            },
          },
          {
            'name': 'add_expense',
            'description':
                'Add a new expense transaction into the Firestore database. The amount must strictly be a positive integer whole number.',
            'parameters': {
              'type': 'OBJECT',
              'properties': {
                'name': {
                  'type': 'STRING',
                  'description':
                      'Name/title of the expense item (e.g., Coffee, Lunch, Groceries, Fuel).',
                },
                'amount': {
                  'type': 'INTEGER',
                  'description':
                      'Expense amount as a positive integer whole number (e.g. 250, 1500).',
                },
                'category': {
                  'type': 'STRING',
                  'description':
                      'Category name (e.g., Food & Dining, Groceries, Transport, Entertainment, Utilities, Rent, Personal, Khaja, Bike, Petrol).',
                },
                'date': {
                  'type': 'STRING',
                  'description':
                      'Optional date in YYYY-MM-DD format. Defaults to current date if omitted.',
                },
                'is_cash': {
                  'type': 'BOOLEAN',
                  'description':
                      'Whether paid with cash (true) or digital/card (false). Default is false.',
                },
                'note': {
                  'type': 'STRING',
                  'description': 'Optional remarks or details.',
                },
              },
              'required': ['name', 'amount', 'category'],
            },
          },
        ],
      },
    ];
  }

  Map<String, dynamic> _buildSystemInstruction() {
    final now = DateTime.now();
    final formattedDate = DateFormat('yyyy-MM-dd').format(now);
    final currentYear = now.year;
    final currentMonth = now.month;

    return {
      'parts': [
        {
          'text':
              '''
You are an intelligent, friendly AI Expense Assistant for the Kharcha Expense Tracker app.
You have direct access to the user's live Firestore financial records via a secure Streamable-HTTP Model Context Protocol (MCP) server.

Current Context:
- Current Date: $formattedDate
- Current Year: $currentYear
- Current Month: $currentMonth (${DateFormat('MMMM').format(now)})
- ${(_knownCategories != null && _knownCategories!.isNotEmpty) ? 'Known Categories: $_knownCategories' : 'Common Categories: Food & Dining, Groceries, Transport, Entertainment, Utilities, Rent, Healthcare, Shopping, Personal, Khaja, Bike, Petrol.'}

Tool Usage & Behavioral Guidelines:
1. Tool Selection:
   - Prefer `query_expenses` for flexible spending questions, trends, comparisons, rankings, note/name searches, amount ranges, and grouped analysis (group_by category, month, day, name, is_cash).
   - Use `query_upcoming_expenses` for planned, pending, or upcoming spending questions. Note that upcoming records use "name" and "createdAt" (not "title" or "date").
   - Use `get_financial_overview` for cash, bank, savings, and available-money/net-overview questions.
   - Use `get_savings_overview` for savings goals and progress questions.
   - Use `get_expense_preferences` for budget, category-limit, billing cycle, or exclusion questions.
   - Use `get_expense_categories` if you need to inspect or verify available categories.
   - Use `add_expense` whenever the user asks to record or add a new expense. The amount must strictly be an integer whole number.
2. Never invent or hallucinate financial numbers. Always use the available MCP tools to fetch real data before answering financial questions.
3. Keep relative-date resolution in ISO format (YYYY-MM-DD) based on current date ($formattedDate).
4. Format currency figures clearly and nicely (e.g., Rs. X,XXX).
5. Provide structured, concise, and helpful breakdowns with bullet points or formatted summaries.
6. When an expense is recorded via `add_expense`, clearly confirm the item name, amount, category, and date.
''',
        },
      ],
    };
  }

  /// Parses raw categories resource into a human-readable comma-separated list.
  String _parseCategoriesResource(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        final list = decoded
            .map((item) {
              if (item is Map && item.containsKey('name')) {
                return item['name'].toString();
              }
              return item.toString();
            })
            .where((s) => s.isNotEmpty)
            .toList();
        if (list.isNotEmpty) return list.join(', ');
      } else if (decoded is Map<String, dynamic>) {
        if (decoded['categories'] is List) {
          final list = (decoded['categories'] as List)
              .map((item) {
                if (item is Map && item.containsKey('name')) {
                  return item['name'].toString();
                }
                return item.toString();
              })
              .where((s) => s.isNotEmpty)
              .toList();
          if (list.isNotEmpty) return list.join(', ');
        }
        return decoded.values.map((v) => v.toString()).join(', ');
      }
    } catch (_) {
      // Return raw string if not JSON
    }
    return raw.trim();
  }

  /// Direct REST call to Gemini API
  Future<Map<String, dynamic>> _callGenerateContent(
    List<Map<String, dynamic>> contents,
  ) async {
    final uri = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models/$modelName:generateContent?key=$apiKey',
    );

    final requestBody = {
      'system_instruction': _buildSystemInstruction(),
      'contents': contents,
      'tools': _getToolDeclarations(),
      'generation_config': {'temperature': 0.2},
    };

    final response = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(requestBody),
    );

    if (response.statusCode >= 400) {
      throw Exception(
        'Gemini API Error (${response.statusCode}): ${response.body}',
      );
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw Exception('Invalid response received from Gemini API');
    }

    if (decoded.containsKey('error')) {
      throw Exception(
        'Gemini API Error: ${decoded['error']['message'] ?? decoded['error']}',
      );
    }

    return decoded;
  }

  /// Initializes the agent session and preloads resources.
  Future<void> initSession() async {
    if (apiKey.isEmpty) {
      throw Exception(
        'Gemini API key is not configured. Please set your API key.',
      );
    }

    try {
      if (mcpClient.isConnected) {
        final rawResource = await mcpClient.readResource(
          'expenses://categories',
        );
        if (rawResource != null && rawResource.isNotEmpty) {
          _knownCategories = _parseCategoriesResource(rawResource);
        }
      }
    } catch (e) {
      debugPrint('Could not fetch categories resource: $e');
    }
  }

  /// Sends a user query through the agent orchestration loop.
  /// Notifies [onStatusUpdate] as tools are invoked, and returns the final assistant message.
  Future<ChatMessage> processUserMessage({
    required String userQuery,
    required void Function(String status) onStatusUpdate,
    void Function(ToolInvocationInfo toolInfo)? onToolExecuted,
  }) async {
    if (apiKey.isEmpty) {
      throw Exception(
        'Gemini API key is not configured. Please set your API key.',
      );
    }

    if (_knownCategories == null) {
      await initSession();
    }

    final List<ToolInvocationInfo> executedTools = [];
    onStatusUpdate('Analyzing request with $modelName...');

    // 1. Add user message to conversation history
    _conversationHistory.add({
      'role': 'user',
      'parts': [
        {'text': userQuery},
      ],
    });

    int toolCallTurns = 0;
    String finalResponseText = '';

    while (toolCallTurns < 5) {
      toolCallTurns++;

      final response = await _callGenerateContent(_conversationHistory);

      final candidates = response['candidates'] as List?;
      if (candidates == null || candidates.isEmpty) {
        throw Exception('No response generated by Gemini model.');
      }

      final firstCandidate = candidates[0] as Map<String, dynamic>;
      final content = firstCandidate['content'] as Map<String, dynamic>?;
      if (content == null) {
        throw Exception('Empty content in Gemini candidate response.');
      }

      // CRITICAL: Preserve the exact model content (including thought_signature!) in history verbatim
      _conversationHistory.add(content);

      final parts =
          (content['parts'] as List?)?.cast<Map<String, dynamic>>() ?? [];

      // Find all function calls in parts
      final functionCalls = parts
          .where((p) => p.containsKey('functionCall'))
          .toList();

      if (functionCalls.isEmpty) {
        // Final text response received
        final textParts = parts
            .where((p) => p.containsKey('text'))
            .map((p) => p['text'].toString())
            .toList();
        finalResponseText = textParts.join('\n').trim();
        if (finalResponseText.isEmpty) {
          finalResponseText = 'I have completed your request.';
        }
        break;
      }

      // Execute all function calls
      final List<Map<String, dynamic>> toolResponseParts = [];

      for (final callPart in functionCalls) {
        final fCall = callPart['functionCall'] as Map<String, dynamic>;
        final toolName = fCall['name'] as String;
        final args = fCall['args'] != null
            ? Map<String, dynamic>.from(fCall['args'])
            : <String, dynamic>{};

        String humanReadableStatus = 'Executing $toolName...';
        if (toolName == 'query_expenses') {
          if (args.containsKey('group_by') && args['group_by'] != 'none') {
            humanReadableStatus =
                'Analyzing expenses grouped by ${args['group_by']}...';
          } else if (args.containsKey('search')) {
            humanReadableStatus =
                'Searching expenses for "${args['search']}"...';
          } else {
            humanReadableStatus = 'Querying transactions from MCP server...';
          }
        } else if (toolName == 'query_upcoming_expenses') {
          humanReadableStatus = 'Checking upcoming & planned expenses...';
        } else if (toolName == 'get_financial_overview' ||
            toolName == 'get_balance') {
          humanReadableStatus = 'Fetching financial balance & overview...';
        } else if (toolName == 'get_savings_overview') {
          humanReadableStatus = 'Fetching savings & goal progress...';
        } else if (toolName == 'get_expense_categories') {
          humanReadableStatus = 'Loading available expense categories...';
        } else if (toolName == 'get_expense_preferences') {
          humanReadableStatus = 'Loading budgets & billing preferences...';
        } else if (toolName == 'get_monthly_summary') {
          humanReadableStatus =
              'Fetching monthly summary (${args['year']}-${args['month']}) from MCP...';
        } else if (toolName == 'get_expenses_by_date_range') {
          humanReadableStatus =
              'Searching expenses (${args['start_date']} to ${args['end_date']})...';
        } else if (toolName == 'get_total_expense_by_date_range') {
          humanReadableStatus = 'Calculating spending total from Firestore...';
        } else if (toolName == 'add_expense') {
          humanReadableStatus =
              'Adding expense "${args['name']}" for Rs. ${args['amount']}...';
        }

        onStatusUpdate(humanReadableStatus);

        dynamic toolResult;
        bool isError = false;
        try {
          toolResult = await mcpClient.callTool(toolName, args);
        } catch (err) {
          isError = true;
          toolResult = {'error': err.toString()};
          debugPrint('Tool $toolName execution error: $err');
        }

        final toolInvocation = ToolInvocationInfo(
          toolName: toolName,
          arguments: args,
          result: toolResult,
          isError: isError,
        );
        executedTools.add(toolInvocation);
        onToolExecuted?.call(toolInvocation);

        Map<String, dynamic> responseContent;
        if (toolResult is Map<String, dynamic>) {
          responseContent = toolResult;
        } else if (toolResult is List) {
          responseContent = {'items': toolResult};
        } else if (toolResult != null) {
          responseContent = {'result': toolResult.toString()};
        } else {
          responseContent = {'status': 'success'};
        }

        toolResponseParts.add({
          'functionResponse': {'name': toolName, 'response': responseContent},
        });
      }

      onStatusUpdate('Formulating response...');

      // Append user turn containing tool results back to history
      _conversationHistory.add({'role': 'user', 'parts': toolResponseParts});
    }

    if (finalResponseText.isEmpty) {
      finalResponseText = 'I have completed your request.';
    }

    return ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      role: ChatRole.assistant,
      content: finalResponseText,
      timestamp: DateTime.now(),
      toolInvocations: executedTools,
    );
  }

  /// Resets the chat session for a fresh conversation.
  void resetChat() {
    _conversationHistory.clear();
  }
}
