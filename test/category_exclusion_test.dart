import 'package:expense_tracker_flutter/models/expense_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Category Exclusion & Frequent Expense Calculation Tests', () {
    test('Calculates total, excluded, and frequent spending accurately', () {
      final expenses = [
        Expense(
          id: '1',
          name: 'House Rent',
          category: 'rent',
          createAt: '2026-08-20T10:00:00.000',
          updatedAt: '2026-08-20T10:00:00.000',
          amount: 20000,
          isCash: false,
        ),
        Expense(
          id: '2',
          name: 'Groceries',
          category: 'grocery',
          createAt: '2026-08-21T11:00:00.000',
          updatedAt: '2026-08-21T11:00:00.000',
          amount: 3500,
          isCash: true,
        ),
        Expense(
          id: '3',
          name: 'Lunch',
          category: 'food',
          createAt: '2026-08-21T13:00:00.000',
          updatedAt: '2026-08-21T13:00:00.000',
          amount: 600,
          isCash: true,
        ),
        Expense(
          id: '4',
          name: 'Laptop Repair',
          category: 'utils',
          createAt: '2026-08-21T14:00:00.000',
          updatedAt: '2026-08-21T14:00:00.000',
          amount: 4000,
          isCash: false,
        ),
      ];

      final total = expenses.fold<int>(0, (sum, e) => sum + e.amount);
      expect(total, 28100);

      final excludedCategories = {'rent', 'utils'};
      final frequentExpenses = expenses
          .where((e) => !excludedCategories.contains(e.category.toLowerCase()))
          .toList();

      final frequentTotal =
          frequentExpenses.fold<int>(0, (sum, e) => sum + e.amount);
      final excludedTotal = total - frequentTotal;

      expect(frequentTotal, 4100); // groceries (3500) + lunch (600)
      expect(excludedTotal, 24000); // rent (20000) + utils (4000)
    });
  });
}
