import 'package:expense_tracker_flutter/features/chat/models/chat_message.dart';
import 'package:expense_tracker_flutter/features/chat/widgets/chat_message_bubble.dart';
import 'package:expense_tracker_flutter/features/chat/widgets/quick_prompt_chips.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AI Chat Feature & MCP Model Tests', () {
    test('ChatMessage properties and copyWith operate properly', () {
      final now = DateTime(2026, 8, 26, 16, 0);
      final userMessage = ChatMessage(
        id: 'msg_1',
        role: ChatRole.user,
        content: 'How much did I spend in August 2026?',
        timestamp: now,
      );

      expect(userMessage.isUser, isTrue);
      expect(userMessage.isAssistant, isFalse);
      expect(userMessage.isSystem, isFalse);
      expect(userMessage.content, 'How much did I spend in August 2026?');

      final assistantMessage = userMessage.copyWith(
        id: 'msg_2',
        role: ChatRole.assistant,
        content: 'You spent Rs. 92,009 in August 2026.',
        toolInvocations: [
          const ToolInvocationInfo(
            toolName: 'query_expenses',
            arguments: {'start_date': '2026-08-01', 'end_date': '2026-08-31'},
            result: {'total_spent': 92009.0},
          ),
        ],
      );

      expect(assistantMessage.isUser, isFalse);
      expect(assistantMessage.isAssistant, isTrue);
      expect(assistantMessage.toolInvocations.length, 1);
      expect(assistantMessage.toolInvocations.first.toolName, 'query_expenses');
    });

    testWidgets(
      'ChatMessageBubble renders user, assistant, and MCP tool badges properly',
      (tester) async {
        final userMsg = ChatMessage(
          id: '1',
          role: ChatRole.user,
          content: 'Hello AI',
          timestamp: DateTime(2026, 8, 26, 12, 0),
        );

        final assistantMsg = ChatMessage(
          id: '2',
          role: ChatRole.assistant,
          content:
              '### August Summary\n* **Total:** Rs. 92,009\n* **Transactions:** 98',
          timestamp: DateTime(2026, 8, 26, 12, 1),
          toolInvocations: const [
            ToolInvocationInfo(
              toolName: 'query_expenses',
              arguments: {'start_date': '2026-08-01', 'end_date': '2026-08-31'},
            ),
            ToolInvocationInfo(
              toolName: 'get_financial_overview',
              arguments: {},
            ),
          ],
        );

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Column(
                children: [
                  ChatMessageBubble(message: userMsg),
                  ChatMessageBubble(message: assistantMsg),
                ],
              ),
            ),
          ),
        );

        expect(find.text('Hello AI'), findsOneWidget);
        expect(find.text('August Summary'), findsOneWidget);
        expect(find.text('MCP: Query Expenses'), findsOneWidget);
        expect(find.text('MCP: Financial Overview'), findsOneWidget);
      },
    );

    testWidgets('QuickPromptChips triggers prompt callback when tapped', (
      tester,
    ) async {
      String? selectedPrompt;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: QuickPromptChips(
              onSelectPrompt: (prompt) {
                selectedPrompt = prompt;
              },
            ),
          ),
        ),
      );

      final chipFinder = find.text('📊 August 2026 Summary');
      expect(chipFinder, findsOneWidget);

      await tester.tap(chipFinder);
      await tester.pump();

      expect(
        selectedPrompt,
        'Give me a summary of my spending in August 2026.',
      );
    });
  });
}
