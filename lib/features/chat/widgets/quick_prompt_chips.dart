import 'package:expense_tracker_flutter/constants/app_color.dart';
import 'package:flutter/material.dart';

class QuickPromptChips extends StatelessWidget {
  final void Function(String prompt) onSelectPrompt;

  const QuickPromptChips({super.key, required this.onSelectPrompt});

  static const List<Map<String, String>> _prompts = [
    {
      'label': '📊 August 2026 Summary',
      'query': 'Give me a summary of my spending in August 2026.',
    },
    {
      'label': '🍔 Food spending this month',
      'query': 'How much have I spent on Food and Khaja this month?',
    },
    {
      'label': '➕ Add Rs. 150 for Lunch',
      'query': 'Add an expense: Rs. 150 for Lunch under Food category today.',
    },
    {
      'label': '📅 Recent Transactions',
      'query': 'Show me my last 5 expenses with details.',
    },
    {
      'label': '🛵 Bike & Fuel',
      'query': 'How much did I spend on Bike and Petrol in August 2026?',
    },
    {
      'label': '💡 Highest Spending Category',
      'query':
          'What is my highest spending category this month and how much was spent?',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      height: 44,
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _prompts.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final item = _prompts[index];
          return ActionChip(
            elevation: 0,
            pressElevation: 1,
            backgroundColor: isDark
                ? AppColor.darkSurfaceCard
                : AppColor.primary.withValues(alpha: 0.08),
            side: BorderSide(
              color: isDark
                  ? Colors.white12
                  : AppColor.primary.withValues(alpha: 0.25),
              width: 1,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            label: Text(
              item['label']!,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.white70 : AppColor.primary,
              ),
            ),
            onPressed: () => onSelectPrompt(item['query']!),
          );
        },
      ),
    );
  }
}
