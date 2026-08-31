import 'package:expense_tracker_flutter/constants/app_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../models/chat_message.dart';

class ChatMessageBubble extends StatelessWidget {
  final ChatMessage message;

  const ChatMessageBubble({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isUser = message.isUser;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: isUser
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isUser) ...[
            Container(
              margin: const EdgeInsets.only(right: 10, top: 2),
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: message.isError
                    ? Colors.red.withValues(alpha: 0.15)
                    : AppColor.primary.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(
                message.isError
                    ? Icons.error_outline_rounded
                    : Icons.auto_awesome_rounded,
                color: message.isError ? Colors.red : AppColor.primary,
                size: 18,
              ),
            ),
          ],
          Flexible(
            child: Column(
              crossAxisAlignment: isUser
                  ? CrossAxisAlignment.end
                  : CrossAxisAlignment.start,
              children: [
                // Tool invocation badge(s)
                if (message.toolInvocations.isNotEmpty) ...[
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: message.toolInvocations.map((tool) {
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        margin: const EdgeInsets.only(bottom: 6),
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xff1e293b)
                              : const Color(0xffE2E8F0),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: isDark
                                ? const Color(0xff334155)
                                : const Color(0xffCBD5E1),
                            width: 0.8,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              _getToolIcon(tool.toolName),
                              size: 13,
                              color: AppColor.primary,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              'MCP: ${_formatToolName(tool.toolName)}',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: isDark
                                    ? Colors.grey[300]
                                    : const Color(0xff334155),
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ],

                // Bubble container
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 11,
                  ),
                  decoration: BoxDecoration(
                    color: isUser
                        ? AppColor.primary
                        : (message.isError
                              ? (isDark
                                    ? const Color(0xff3f1a1a)
                                    : const Color(0xffFEE2E2))
                              : (isDark
                                    ? AppColor.darkSurfaceCard
                                    : const Color(0xffF8FAFC))),
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(18),
                      topRight: const Radius.circular(18),
                      bottomLeft: isUser
                          ? const Radius.circular(18)
                          : const Radius.circular(4),
                      bottomRight: isUser
                          ? const Radius.circular(4)
                          : const Radius.circular(18),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(
                          alpha: isDark ? 0.2 : 0.04,
                        ),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                    border: Border.all(
                      color: isUser
                          ? Colors.transparent
                          : (message.isError
                                ? Colors.red.withValues(alpha: 0.3)
                                : (isDark
                                      ? Colors.white10
                                      : const Color(0xffE2E8F0))),
                      width: 1,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _FormattedMessageText(
                        text: message.content,
                        isUser: isUser,
                        isError: message.isError,
                      ),
                    ],
                  ),
                ),

                // Timestamp and actions row
                Padding(
                  padding: const EdgeInsets.only(top: 4, left: 4, right: 4),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        DateFormat('h:mm a').format(message.timestamp),
                        style: TextStyle(
                          fontSize: 10,
                          color: isDark ? Colors.grey[500] : Colors.grey[600],
                        ),
                      ),
                      if (!isUser) ...[
                        const SizedBox(width: 8),
                        InkWell(
                          onTap: () {
                            Clipboard.setData(
                              ClipboardData(text: message.content),
                            );
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Copied to clipboard'),
                                duration: Duration(seconds: 1),
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          },
                          child: Icon(
                            Icons.copy_rounded,
                            size: 13,
                            color: isDark ? Colors.grey[500] : Colors.grey[600],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (isUser) ...[
            Container(
              margin: const EdgeInsets.only(left: 10, top: 2),
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: AppColor.primary.withValues(alpha: 0.2),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.person_rounded,
                color: Colors.white,
                size: 18,
              ),
            ),
          ],
        ],
      ),
    );
  }

  IconData _getToolIcon(String toolName) {
    switch (toolName) {
      case 'query_expenses':
      case 'get_expenses_by_date_range':
        return Icons.manage_search_rounded;
      case 'query_upcoming_expenses':
        return Icons.pending_actions_rounded;
      case 'get_financial_overview':
        return Icons.account_balance_wallet_rounded;
      case 'get_savings_overview':
        return Icons.savings_rounded;
      case 'get_expense_categories':
        return Icons.category_rounded;
      case 'get_expense_preferences':
        return Icons.tune_rounded;
      case 'get_monthly_summary':
        return Icons.pie_chart_outline_rounded;
      case 'get_total_expense_by_date_range':
        return Icons.calculate_rounded;
      case 'add_expense':
        return Icons.add_circle_outline_rounded;
      default:
        return Icons.construction_rounded;
    }
  }

  String _formatToolName(String toolName) {
    switch (toolName) {
      case 'query_expenses':
        return 'Query Expenses';
      case 'query_upcoming_expenses':
        return 'Upcoming Expenses';
      case 'get_financial_overview':
        return 'Financial Overview';
      case 'get_savings_overview':
        return 'Savings Overview';
      case 'get_expense_categories':
        return 'Expense Categories';
      case 'get_expense_preferences':
        return 'Preferences & Budgets';
      case 'get_monthly_summary':
        return 'Monthly Summary';
      case 'get_expenses_by_date_range':
        return 'Date Range Query';
      case 'get_total_expense_by_date_range':
        return 'Total Calculation';
      case 'add_expense':
        return 'Add Expense';
      default:
        return toolName.replaceAll('_', ' ');
    }
  }
}

/// Lightweight parser for markdown bold, bullet points, headers and lists.
class _FormattedMessageText extends StatelessWidget {
  final String text;
  final bool isUser;
  final bool isError;

  const _FormattedMessageText({
    required this.text,
    required this.isUser,
    required this.isError,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final baseColor = isUser
        ? Colors.white
        : (isError
              ? (isDark ? const Color(0xffFCA5A5) : const Color(0xff991B1B))
              : (isDark ? Colors.grey[200] : const Color(0xff1E293B)));

    final lines = text.split('\n');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: lines.map((line) {
        final trimmed = line.trim();

        if (trimmed.isEmpty) {
          return const SizedBox(height: 6);
        }

        // Header ###
        if (trimmed.startsWith('###') ||
            trimmed.startsWith('##') ||
            trimmed.startsWith('#')) {
          final cleanHeader = trimmed.replaceAll(RegExp(r'^#+\s*'), '');
          return Padding(
            padding: const EdgeInsets.only(top: 6, bottom: 4),
            child: Text(
              cleanHeader,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: baseColor,
              ),
            ),
          );
        }

        // Bullet point * or -
        if (trimmed.startsWith('* ') || trimmed.startsWith('- ')) {
          final content = trimmed.substring(2);
          return Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 3),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '• ',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: isUser ? Colors.white70 : AppColor.primary,
                  ),
                ),
                Expanded(
                  child: _buildRichInlineText(content, baseColor, isUser),
                ),
              ],
            ),
          );
        }

        // Regular line
        return Padding(
          padding: const EdgeInsets.only(bottom: 3),
          child: _buildRichInlineText(line, baseColor, isUser),
        );
      }).toList(),
    );
  }

  Widget _buildRichInlineText(String text, Color? baseColor, bool isUser) {
    final List<InlineSpan> spans = [];
    final pattern = RegExp(r'(\*\*.*?\*\*|\*.*?\*|`.*?`)');
    int lastEnd = 0;

    for (final match in pattern.allMatches(text)) {
      if (match.start > lastEnd) {
        spans.add(
          TextSpan(
            text: text.substring(lastEnd, match.start),
            style: TextStyle(color: baseColor, fontSize: 14, height: 1.4),
          ),
        );
      }

      final matchedStr = match.group(0)!;
      if (matchedStr.startsWith('**') && matchedStr.endsWith('**')) {
        spans.add(
          TextSpan(
            text: matchedStr.substring(2, matchedStr.length - 2),
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: baseColor,
              fontSize: 14,
              height: 1.4,
            ),
          ),
        );
      } else if (matchedStr.startsWith('*') && matchedStr.endsWith('*')) {
        spans.add(
          TextSpan(
            text: matchedStr.substring(1, matchedStr.length - 1),
            style: TextStyle(
              fontStyle: FontStyle.italic,
              color: baseColor,
              fontSize: 14,
              height: 1.4,
            ),
          ),
        );
      } else if (matchedStr.startsWith('`') && matchedStr.endsWith('`')) {
        spans.add(
          TextSpan(
            text: matchedStr.substring(1, matchedStr.length - 1),
            style: TextStyle(
              fontFamily: 'monospace',
              fontSize: 13,
              color: isUser ? Colors.white : AppColor.primary,
              backgroundColor: isUser
                  ? Colors.black26
                  : AppColor.primary.withValues(alpha: 0.1),
            ),
          ),
        );
      }
      lastEnd = match.end;
    }

    if (lastEnd < text.length) {
      spans.add(
        TextSpan(
          text: text.substring(lastEnd),
          style: TextStyle(color: baseColor, fontSize: 14, height: 1.4),
        ),
      );
    }

    return SelectableText.rich(TextSpan(children: spans));
  }
}
