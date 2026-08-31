import 'package:expense_tracker_flutter/features/settings/controller/settings_controller.dart';
import 'package:expense_tracker_flutter/utils/expense_utils.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:nepali_utils/nepali_utils.dart';

class NepaliCycleState {
  final int year;
  final int month; // 1 to 12

  NepaliCycleState({required this.year, required this.month});

  DateRange getCycle(int startDay, [int? endDay]) {
    return ExpenseUtils.getNepaliBillingCycleForMonth(
      year: year,
      month: month,
      startDay: startDay,
      endDay: endDay,
    );
  }

  String get monthName {
    final dt = NepaliDateTime(year, month, 1);
    return NepaliDateFormat('MMMM').format(dt);
  }

  bool isCurrent(int startDay, [int? endDay]) {
    final currentCycle = ExpenseUtils.getNepaliBillingCycle(
      startDay: startDay,
      endDay: endDay,
    );
    return currentCycle.start.year == year && currentCycle.start.month == month;
  }

  NepaliCycleState copyWith({int? year, int? month}) {
    return NepaliCycleState(
      year: year ?? this.year,
      month: month ?? this.month,
    );
  }
}

final nepaliCycleProvider =
    StateNotifierProvider<NepaliCycleNotifier, NepaliCycleState>((ref) {
      final settings = ref.watch(settingsControllerProvider).value;
      final startDay = settings?.billingStartDay ?? 7;
      final endDay = settings?.billingEndDay;
      final defaultCycle = ExpenseUtils.getNepaliBillingCycle(
        startDay: startDay,
        endDay: endDay,
      );
      return NepaliCycleNotifier(
        NepaliCycleState(
          year: defaultCycle.start.year,
          month: defaultCycle.start.month,
        ),
      );
    });

class NepaliCycleNotifier extends StateNotifier<NepaliCycleState> {
  NepaliCycleNotifier(super.initialState);

  void goToPreviousMonth() {
    if (state.month == 1) {
      state = state.copyWith(year: state.year - 1, month: 12);
    } else {
      state = state.copyWith(month: state.month - 1);
    }
  }

  void goToNextMonth() {
    if (state.month == 12) {
      state = state.copyWith(year: state.year + 1, month: 1);
    } else {
      state = state.copyWith(month: state.month + 1);
    }
  }

  void selectMonth(int year, int month) {
    state = NepaliCycleState(year: year, month: month);
  }

  void resetToCurrent(int startDay, [int? endDay]) {
    final currentCycle = ExpenseUtils.getNepaliBillingCycle(
      startDay: startDay,
      endDay: endDay,
    );
    state = NepaliCycleState(
      year: currentCycle.start.year,
      month: currentCycle.start.month,
    );
  }
}
