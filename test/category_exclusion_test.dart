import 'package:expense_tracker_flutter/models/expense_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Category and Specific Expense Exclusion Calculation Tests', () {
    final expenses = [
      Expense(
        id: '1',
        docId: 'doc_1',
        name: 'House Rent',
        category: 'rent',
        createAt: '2026-08-20T10:00:00.000',
        updatedAt: '2026-08-20T10:00:00.000',
        amount: 20000,
        isCash: false,
      ),
      Expense(
        id: '2',
        docId: 'doc_2',
        name: 'Groceries',
        category: 'grocery',
        createAt: '2026-08-21T11:00:00.000',
        updatedAt: '2026-08-21T11:00:00.000',
        amount: 3500,
        isCash: true,
      ),
      Expense(
        id: '3',
        docId: 'doc_3',
        name: 'Daily Lunch',
        category: 'food',
        createAt: '2026-08-21T13:00:00.000',
        updatedAt: '2026-08-21T13:00:00.000',
        amount: 600,
        isCash: true,
      ),
      Expense(
        id: '4',
        docId: 'doc_4',
        name: 'One-off Party Dinner',
        category: 'food',
        createAt: '2026-08-21T19:00:00.000',
        updatedAt: '2026-08-21T19:00:00.000',
        amount: 5000,
        isCash: false,
      ),
      Expense(
        id: '5',
        docId: 'doc_5',
        name: 'Laptop Repair',
        category: 'utils',
        createAt: '2026-08-21T14:00:00.000',
        updatedAt: '2026-08-21T14:00:00.000',
        amount: 4000,
        isCash: false,
      ),
    ];

    test('Calculates category level exclusions accurately', () {
      final total = expenses.fold<int>(0, (sum, e) => sum + e.amount);
      expect(total, 33100);

      final excludedCategories = {'rent', 'utils'};
      final frequentExpenses = expenses
          .where((e) => !excludedCategories.contains(e.category.toLowerCase()))
          .toList();

      final frequentTotal = frequentExpenses.fold<int>(
        0,
        (sum, e) => sum + e.amount,
      );
      final excludedTotal = total - frequentTotal;

      expect(
        frequentTotal,
        9100,
      ); // groceries (3500) + daily lunch (600) + party dinner (5000)
      expect(excludedTotal, 24000); // rent (20000) + utils (4000)
    });

    test('Calculates individual expense item exclusions accurately', () {
      final total = expenses.fold<int>(0, (sum, e) => sum + e.amount);

      // Exclude specific one-off party dinner (doc_4) without excluding food category
      final excludedExpenseIds = {'doc_4'};
      final frequentExpenses = expenses
          .where((e) => !excludedExpenseIds.contains(e.docId ?? e.id))
          .toList();

      final frequentTotal = frequentExpenses.fold<int>(
        0,
        (sum, e) => sum + e.amount,
      );
      final excludedTotal = total - frequentTotal;

      expect(frequentTotal, 28100); // 33100 - 5000
      expect(excludedTotal, 5000);
    });

    test('Combines whole category and specific item exclusions seamlessly', () {
      final total = expenses.fold<int>(0, (sum, e) => sum + e.amount);

      // Exclude rent and utils by category, AND exclude doc_4 (party dinner) specifically
      final excludedCategories = {'rent', 'utils'};
      final excludedExpenseIds = {'doc_4'};

      final frequentExpenses = expenses.where((e) {
        final cat = e.category.toLowerCase().trim();
        final id = e.docId ?? e.id;
        return !excludedCategories.contains(cat) &&
            !excludedExpenseIds.contains(id);
      }).toList();

      final frequentTotal = frequentExpenses.fold<int>(
        0,
        (sum, e) => sum + e.amount,
      );
      final excludedTotal = total - frequentTotal;

      // Frequent: groceries (3500) + daily lunch (600) = 4100
      expect(frequentTotal, 4100);
      // Excluded: rent (20000) + utils (4000) + party dinner (5000) = 29000
      expect(excludedTotal, 29000);
    });
  });
}
