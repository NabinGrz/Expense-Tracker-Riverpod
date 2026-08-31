import 'package:nepali_utils/nepali_utils.dart';

import '../models/expense_model.dart';
import '../shared/provider/sort_by_provider.dart';

class ExpenseUtils {
  ExpenseUtils._();

  static void sortBy(List<Expense> expenses, SortBy sortBy) {
    expenses.sort((a, b) {
      if (sortBy == SortBy.lowtohigh) {
        return a.amount.compareTo(b.amount);
      } else if (sortBy == SortBy.hightolow) {
        return b.amount.compareTo(a.amount);
      } else if (sortBy == SortBy.highTolowDate) {
        return b.createAt.compareTo(a.createAt);
      } else if (sortBy == SortBy.lowTohighDate) {
        return a.createAt.compareTo(b.createAt);
      } else if (sortBy == SortBy.ascending) {
        return a.name.compareTo(b.name);
      } else if (sortBy == SortBy.descending) {
        return b.name.compareTo(a.name);
      }
      return 0;
    });
  }

  static DateRange getNepaliBillingCycle({int startDay = 7, int? endDay}) {
    final now = NepaliDateTime.now();
    if (endDay != null && endDay >= startDay) {
      return getNepaliBillingCycleForMonth(
        year: now.year,
        month: now.month,
        startDay: startDay,
        endDay: endDay,
      );
    }

    if (now.day >= startDay) {
      return getNepaliBillingCycleForMonth(
        year: now.year,
        month: now.month,
        startDay: startDay,
        endDay: endDay,
      );
    } else {
      final prevMonth = now.month == 1 ? 12 : now.month - 1;
      final prevYear = now.month == 1 ? now.year - 1 : now.year;
      return getNepaliBillingCycleForMonth(
        year: prevYear,
        month: prevMonth,
        startDay: startDay,
        endDay: endDay,
      );
    }
  }

  static DateRange getNepaliBillingCycleForMonth({
    required int year,
    required int month,
    int startDay = 7,
    int? endDay,
  }) {
    final start = NepaliDateTime(year, month, startDay);
    if (endDay != null) {
      if (endDay >= startDay) {
        // Same month (e.g. 1st to 30th)
        final nextDay = NepaliDateTime(
          year,
          month,
          endDay,
        ).add(const Duration(days: 1));
        return DateRange(start: start, end: nextDay);
      } else {
        // Spans across months (e.g. 7th of this month to 6th of next month)
        final nextMonth = month == 12 ? 1 : month + 1;
        final nextYear = month == 12 ? year + 1 : year;
        final nextDay = NepaliDateTime(
          nextYear,
          nextMonth,
          endDay,
        ).add(const Duration(days: 1));
        return DateRange(start: start, end: nextDay);
      }
    } else {
      final nextMonth = month == 12 ? 1 : month + 1;
      final nextYear = month == 12 ? year + 1 : year;
      final end = NepaliDateTime(nextYear, nextMonth, startDay);
      return DateRange(start: start, end: end);
    }
  }
}

class DateRange {
  final NepaliDateTime start;
  final NepaliDateTime end;
  DateRange({required this.start, required this.end});

  NepaliDateTime get displayEnd => end.subtract(const Duration(days: 1));

  String get displayCycleText =>
      "${NepaliDateFormat('MMMM d').format(start)} – ${NepaliDateFormat('MMMM d, y').format(displayEnd)}";
}
