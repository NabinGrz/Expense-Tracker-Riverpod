import 'package:expense_tracker_flutter/utils/expense_utils.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Nepali Billing & Salary Cycle Tests', () {
    test(
      'getNepaliBillingCycleForMonth computes start and end dates correctly with default endDay',
      () {
        final cycle = ExpenseUtils.getNepaliBillingCycleForMonth(
          year: 2081,
          month: 5, // Bhadra
          startDay: 7,
        );

        expect(cycle.start.year, 2081);
        expect(cycle.start.month, 5); // Bhadra
        expect(cycle.start.day, 7);

        expect(cycle.end.year, 2081);
        expect(cycle.end.month, 6); // Ashwin
        expect(cycle.end.day, 7);

        expect(cycle.displayEnd.year, 2081);
        expect(cycle.displayEnd.month, 6); // Ashwin
        expect(cycle.displayEnd.day, 6);
      },
    );

    test(
      'getNepaliBillingCycleForMonth computes custom endDay spanning next month',
      () {
        final cycle = ExpenseUtils.getNepaliBillingCycleForMonth(
          year: 2081,
          month: 5, // Bhadra
          startDay: 10,
          endDay: 9,
        );

        expect(cycle.start.year, 2081);
        expect(cycle.start.month, 5);
        expect(cycle.start.day, 10);

        expect(cycle.displayEnd.year, 2081);
        expect(cycle.displayEnd.month, 6);
        expect(cycle.displayEnd.day, 9);
      },
    );

    test(
      'getNepaliBillingCycleForMonth computes same month cycle (e.g. 1st to 30th)',
      () {
        final cycle = ExpenseUtils.getNepaliBillingCycleForMonth(
          year: 2081,
          month: 5, // Bhadra
          startDay: 1,
          endDay: 30,
        );

        expect(cycle.start.year, 2081);
        expect(cycle.start.month, 5);
        expect(cycle.start.day, 1);

        expect(cycle.displayEnd.year, 2081);
        expect(cycle.displayEnd.month, 5);
        expect(cycle.displayEnd.day, 30);
      },
    );

    test(
      'getNepaliBillingCycleForMonth handles year transition on Chaitra (Month 12)',
      () {
        final cycle = ExpenseUtils.getNepaliBillingCycleForMonth(
          year: 2081,
          month: 12, // Chaitra
          startDay: 1,
        );

        expect(cycle.start.year, 2081);
        expect(cycle.start.month, 12); // Chaitra
        expect(cycle.start.day, 1);

        expect(cycle.end.year, 2082); // Next year
        expect(cycle.end.month, 1); // Baisakh
        expect(cycle.end.day, 1);
      },
    );
  });
}
