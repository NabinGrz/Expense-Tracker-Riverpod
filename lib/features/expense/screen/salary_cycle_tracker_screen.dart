import 'dart:convert';

import 'package:expense_tracker_flutter/constants/app_color.dart';
import 'package:expense_tracker_flutter/extension/iterable_extension.dart';
import 'package:expense_tracker_flutter/extension/num_extension.dart';
import 'package:expense_tracker_flutter/extension/sizebox_extension.dart';
import 'package:expense_tracker_flutter/extension/string_extension.dart';
import 'package:expense_tracker_flutter/features/expense/provider/nepali_cycle_provider.dart';
import 'package:expense_tracker_flutter/features/expense/widgets/create_expense_dialog.dart';
import 'package:expense_tracker_flutter/features/expense/widgets/nepali_month_picker_dialog.dart';
import 'package:expense_tracker_flutter/features/settings/controller/settings_controller.dart';
import 'package:expense_tracker_flutter/helper/expense_query_helper.dart';
import 'package:expense_tracker_flutter/models/expense_model.dart';
import 'package:expense_tracker_flutter/snackbar/snackbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:nepali_utils/nepali_utils.dart';

class SalaryCycleTrackerScreen extends ConsumerStatefulWidget {
  const SalaryCycleTrackerScreen({super.key});

  @override
  ConsumerState<SalaryCycleTrackerScreen> createState() =>
      _SalaryCycleTrackerScreenState();
}

class _SalaryCycleTrackerScreenState
    extends ConsumerState<SalaryCycleTrackerScreen> {
  Set<String>? _customExcludedCategories;
  Set<String>? _customExcludedExpenseIds;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final settings = ref.watch(settingsControllerProvider).value;
    final billingStartDay = settings?.billingStartDay ?? 7;
    final billingEndDay = settings?.billingEndDay;
    final defaultExcludedCategories = settings?.excludedCategories ?? [];
    final defaultExcludedExpenseIds = settings?.excludedExpenseIds ?? [];

    final activeExcludedCategories =
        _customExcludedCategories ??
        Set<String>.from(defaultExcludedCategories);
    final activeExcludedExpenseIds =
        _customExcludedExpenseIds ??
        Set<String>.from(defaultExcludedExpenseIds);

    final activeCycleState = ref.watch(nepaliCycleProvider);
    final cycle = activeCycleState.getCycle(billingStartDay, billingEndDay);
    final isCurrentCycle = activeCycleState.isCurrent(
      billingStartDay,
      billingEndDay,
    );

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          'Salary Cycle Tracker',
          style: TextStyle(
            color: isDark ? Colors.white : Colors.black87,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: theme.scaffoldBackgroundColor,
        iconTheme: IconThemeData(color: isDark ? Colors.white : Colors.black87),
        actions: [
          IconButton(
            tooltip: 'Save Current Exclusions',
            icon: const Icon(Icons.bookmark_added_rounded),
            onPressed: () async {
              HapticFeedback.mediumImpact();
              await ref
                  .read(settingsControllerProvider.notifier)
                  .updateExcludedCategories(activeExcludedCategories.toList());
              await ref
                  .read(settingsControllerProvider.notifier)
                  .updateExcludedExpenseIds(activeExcludedExpenseIds.toList());
              showSnackBar(
                message: 'Saved category and item exclusions!',
                type: SnackBarTypes.Success,
              );
            },
          ),
        ],
      ),
      body: StreamBuilder(
        stream: ExpenseQueryHelper.getExpense(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final allExpenses = snapshot.data!.docs.map((doc) {
            final expense = Expense.fromJson(jsonEncode(doc.data()));
            expense.docId = doc.id;
            return expense;
          }).toList();

          final cycleExpenses = allExpenses.where((element) {
            final expenseDateEnglish = DateTime.parse(element.createAt);
            final expenseDateNepali = expenseDateEnglish.toNepaliDateTime();
            final isWithinCycle =
                expenseDateNepali.compareTo(cycle.start) >= 0 &&
                expenseDateNepali.compareTo(cycle.end) < 0;
            final category = element.category.toLowerCase().trim();
            final isSaving = category == 'saving' || category == 'savings';
            return isWithinCycle && !isSaving;
          }).toList();

          final totalCycleSpend = cycleExpenses.map((e) => e.amount).sum();

          // Group by category
          final Map<String, int> categoryTotals = {};
          for (final exp in cycleExpenses) {
            final cat = exp.category.toLowerCase().trim();
            categoryTotals[cat] = (categoryTotals[cat] ?? 0) + exp.amount;
          }

          final sortedCategories = categoryTotals.keys.toList()
            ..sort(
              (a, b) =>
                  (categoryTotals[b] ?? 0).compareTo(categoryTotals[a] ?? 0),
            );

          // Calculate exclusions (combining category exclusion and specific expense exclusion)
          final excludedExpenses = cycleExpenses.where((exp) {
            final cat = exp.category.toLowerCase().trim();
            final id = exp.docId ?? exp.id;
            return activeExcludedCategories.contains(cat) ||
                activeExcludedExpenseIds.contains(id);
          }).toList();

          final excludedAmount = excludedExpenses.map((e) => e.amount).sum();
          final frequentAmount = (totalCycleSpend - excludedAmount).clamp(
            0,
            totalCycleSpend,
          );
          final frequentPercent = totalCycleSpend > 0
              ? (frequentAmount / totalCycleSpend)
              : 0.0;

          final specificExcludedCount = cycleExpenses.where((exp) {
            final cat = exp.category.toLowerCase().trim();
            final id = exp.docId ?? exp.id;
            return !activeExcludedCategories.contains(cat) &&
                activeExcludedExpenseIds.contains(id);
          }).length;

          return ListView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            children: [
              // Cycle Selector Card
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: theme.cardColor,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isDark
                        ? const Color(0xff334155)
                        : const Color(0xffE2E8F0),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.chevron_left_rounded, size: 28),
                      onPressed: () {
                        HapticFeedback.selectionClick();
                        ref
                            .read(nepaliCycleProvider.notifier)
                            .goToPreviousMonth();
                      },
                    ),
                    InkWell(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        showDialog(
                          context: context,
                          builder: (context) => const NepaliMonthPickerDialog(),
                        );
                      },
                      borderRadius: BorderRadius.circular(12),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Text(
                                  "${activeCycleState.monthName} ${activeCycleState.year} BS",
                                  style: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                4.wGap,
                                Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                  color: isDark
                                      ? Colors.grey[400]
                                      : Colors.grey[600],
                                ),
                                if (isCurrentCycle) ...[
                                  6.wGap,
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColor.primary.withValues(
                                        alpha: 0.15,
                                      ),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      "Active",
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        color: AppColor.primary,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            2.hGap,
                            Text(
                              cycle.displayCycleText,
                              style: TextStyle(
                                fontSize: 12,
                                color: isDark
                                    ? Colors.grey[400]
                                    : Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.chevron_right_rounded, size: 28),
                      onPressed: () {
                        HapticFeedback.selectionClick();
                        ref.read(nepaliCycleProvider.notifier).goToNextMonth();
                      },
                    ),
                  ],
                ),
              ),

              16.hGap,

              // Metrics & Calculation Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: isDark
                        ? [const Color(0xff1E293B), const Color(0xff0F172A)]
                        : [const Color(0xffF0FDF4), const Color(0xffDCFCE7)],
                  ),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: isDark
                        ? const Color(0xff334155)
                        : const Color(0xffBBF7D0),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'FREQUENT LIVING EXPENSE',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.1,
                            color: isDark
                                ? Colors.greenAccent
                                : const Color(0xff166534),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color:
                                (isDark
                                        ? Colors.greenAccent
                                        : const Color(0xff16A34A))
                                    .withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '${(frequentPercent * 100).toStringAsFixed(0)}% of budget',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: isDark
                                  ? Colors.greenAccent
                                  : const Color(0xff166534),
                            ),
                          ),
                        ),
                      ],
                    ),
                    6.hGap,
                    Text(
                      'Rs ${frequentAmount.toCurrency}',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: isDark ? Colors.white : const Color(0xff14532D),
                      ),
                    ),
                    12.hGap,
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: frequentPercent.clamp(0.0, 1.0),
                        minHeight: 6,
                        backgroundColor: isDark
                            ? Colors.grey[700]
                            : const Color(0xffCBD5E1),
                        valueColor: AlwaysStoppedAnimation<Color>(
                          isDark ? Colors.greenAccent : const Color(0xff16A34A),
                        ),
                      ),
                    ),
                    14.hGap,
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Cycle Total Spend',
                              style: TextStyle(
                                fontSize: 11,
                                color: isDark
                                    ? Colors.grey[400]
                                    : Colors.grey[600],
                              ),
                            ),
                            Text(
                              'Rs ${totalCycleSpend.toCurrency}',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: isDark ? Colors.white70 : Colors.black87,
                              ),
                            ),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              'Excluded (${activeExcludedCategories.length} cat, $specificExcludedCount items)',
                              style: TextStyle(
                                fontSize: 11,
                                color: isDark
                                    ? Colors.grey[400]
                                    : Colors.grey[600],
                              ),
                            ),
                            Text(
                              'Rs ${excludedAmount.toCurrency}',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Colors.orangeAccent,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              20.hGap,

              // Categories Exclusions Section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'EXCLUDE CATEGORIES (${sortedCategories.length})',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.1,
                      color: isDark ? Colors.grey[400] : Colors.grey[600],
                    ),
                  ),
                  TextButton(
                    onPressed: () async {
                      HapticFeedback.mediumImpact();
                      await ref
                          .read(settingsControllerProvider.notifier)
                          .updateExcludedCategories(
                            activeExcludedCategories.toList(),
                          );
                      await ref
                          .read(settingsControllerProvider.notifier)
                          .updateExcludedExpenseIds(
                            activeExcludedExpenseIds.toList(),
                          );
                      showSnackBar(
                        message: 'Saved default exclusions!',
                        type: SnackBarTypes.Success,
                      );
                    },
                    child: const Text('Save Defaults'),
                  ),
                ],
              ),

              if (sortedCategories.isEmpty)
                Container(
                  padding: const EdgeInsets.all(20),
                  alignment: Alignment.center,
                  child: Text(
                    'No expenses recorded in this salary cycle.',
                    style: TextStyle(
                      color: isDark ? Colors.grey[400] : Colors.grey[600],
                    ),
                  ),
                )
              else
                ...sortedCategories.map((cat) {
                  final amount = categoryTotals[cat] ?? 0;
                  final isCatExcluded = activeExcludedCategories.contains(cat);

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: InkWell(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(() {
                          final newSet = Set<String>.from(
                            activeExcludedCategories,
                          );
                          if (isCatExcluded) {
                            newSet.remove(cat);
                          } else {
                            newSet.add(cat);
                          }
                          _customExcludedCategories = newSet;
                        });
                      },
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: isCatExcluded
                              ? (isDark
                                    ? Colors.grey[900]?.withValues(alpha: 0.5)
                                    : const Color(0xffF1F5F9))
                              : (isDark
                                    ? const Color(0xff1E293B)
                                    : Colors.white),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: isCatExcluded
                                ? (isDark
                                      ? Colors.grey[800]!
                                      : Colors.grey[300]!)
                                : (isDark
                                      ? const Color(0xff334155)
                                      : const Color(0xffE2E8F0)),
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 22,
                              height: 22,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: isCatExcluded
                                    ? Colors.transparent
                                    : AppColor.primary,
                                border: Border.all(
                                  color: isCatExcluded
                                      ? (isDark
                                            ? Colors.grey[600]!
                                            : Colors.grey[400]!)
                                      : AppColor.primary,
                                  width: 2,
                                ),
                              ),
                              child: isCatExcluded
                                  ? null
                                  : const Icon(
                                      Icons.check,
                                      size: 14,
                                      color: Colors.white,
                                    ),
                            ),
                            12.wGap,
                            Image.asset(
                              cat.getIconPathByCategory,
                              height: 24,
                              width: 24,
                            ),
                            12.wGap,
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    cat.capitalize(),
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: isCatExcluded
                                          ? (isDark
                                                ? Colors.grey[500]
                                                : Colors.grey[500])
                                          : (isDark
                                                ? Colors.white
                                                : Colors.black87),
                                      decoration: isCatExcluded
                                          ? TextDecoration.lineThrough
                                          : null,
                                    ),
                                  ),
                                  if (isCatExcluded)
                                    const Text(
                                      'Whole category excluded',
                                      style: TextStyle(
                                        fontSize: 10,
                                        color: Colors.orangeAccent,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            Text(
                              'Rs ${amount.toCurrency}',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: isCatExcluded
                                    ? (isDark
                                          ? Colors.grey[600]
                                          : Colors.grey[400])
                                    : (isDark ? Colors.white : Colors.black87),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),

              20.hGap,

              // Individual Expenses in Cycle Header & Checklist
              if (cycleExpenses.isNotEmpty) ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'EXPENSES IN THIS CYCLE (${cycleExpenses.length})',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.1,
                        color: isDark ? Colors.grey[400] : Colors.grey[600],
                      ),
                    ),
                    Text(
                      'Tap item to exclude one-offs',
                      style: TextStyle(
                        fontSize: 11,
                        color: isDark ? Colors.grey[400] : Colors.grey[600],
                      ),
                    ),
                  ],
                ),
                12.hGap,
                ...cycleExpenses.map((exp) {
                  final id = exp.docId ?? exp.id;
                  final cat = exp.category.toLowerCase().trim();
                  final isCatExcluded = activeExcludedCategories.contains(cat);
                  final isItemExcluded = activeExcludedExpenseIds.contains(id);
                  final isExcluded = isCatExcluded || isItemExcluded;

                  final expenseDate = DateTime.parse(exp.createAt);

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: InkWell(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        if (isCatExcluded) {
                          showSnackBar(
                            message:
                                '"${cat.capitalize()}" is excluded at category level.',
                            type: SnackBarTypes.Warning,
                          );
                          return;
                        }

                        setState(() {
                          final newSet = Set<String>.from(
                            activeExcludedExpenseIds,
                          );
                          if (isItemExcluded) {
                            newSet.remove(id);
                          } else {
                            newSet.add(id);
                          }
                          _customExcludedExpenseIds = newSet;
                        });
                      },
                      onLongPress: () {
                        HapticFeedback.selectionClick();
                        showDialog(
                          context: context,
                          builder: (context) => CreateUpdateDialog(
                            isUpdate: true,
                            expenseData: exp,
                            isCashPreviously: exp.isCash,
                            docId: exp.docId ?? "from salary cycle",
                          ),
                        );
                      },
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isExcluded
                              ? (isDark
                                    ? Colors.grey[900]?.withValues(alpha: 0.4)
                                    : const Color(0xffF8FAFC))
                              : (isDark
                                    ? const Color(0xff1E293B)
                                    : Colors.white),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isExcluded
                                ? (isDark
                                      ? Colors.grey[800]!
                                      : const Color(0xffE2E8F0))
                                : (isDark
                                      ? const Color(0xff334155)
                                      : const Color(0xffE2E8F0)),
                          ),
                        ),
                        child: Row(
                          children: [
                            // Exclusion Checkbox
                            Container(
                              width: 22,
                              height: 22,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: isExcluded
                                    ? (isCatExcluded
                                          ? Colors.grey.withValues(alpha: 0.3)
                                          : Colors.transparent)
                                    : AppColor.primary,
                                border: Border.all(
                                  color: isExcluded
                                      ? (isCatExcluded
                                            ? Colors.grey
                                            : Colors.orangeAccent)
                                      : AppColor.primary,
                                  width: 2,
                                ),
                              ),
                              child: isExcluded
                                  ? (isItemExcluded && !isCatExcluded
                                        ? const Icon(
                                            Icons.remove,
                                            size: 14,
                                            color: Colors.orangeAccent,
                                          )
                                        : null)
                                  : const Icon(
                                      Icons.check,
                                      size: 14,
                                      color: Colors.white,
                                    ),
                            ),
                            12.wGap,

                            // Category Icon
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color:
                                    (isDark
                                            ? Colors.grey[800]
                                            : const Color(0xffF1F5F9))!
                                        .withValues(
                                          alpha: isExcluded ? 0.4 : 1.0,
                                        ),
                                shape: BoxShape.circle,
                              ),
                              child: Image.asset(
                                cat.getIconPathByCategory,
                                height: 22,
                                width: 22,
                              ),
                            ),
                            12.wGap,

                            // Name, Subtitle, & Date
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    exp.name.isNotEmpty
                                        ? exp.name.capitalize()
                                        : cat.capitalize(),
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: isExcluded
                                          ? (isDark
                                                ? Colors.grey[500]
                                                : Colors.grey[500])
                                          : (isDark
                                                ? Colors.white
                                                : Colors.black87),
                                      decoration: isExcluded
                                          ? TextDecoration.lineThrough
                                          : null,
                                    ),
                                  ),
                                  4.hGap,
                                  Row(
                                    children: [
                                      Text(
                                        DateFormat(
                                          'EEEE, d MMMM',
                                        ).format(expenseDate),
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: isDark
                                              ? Colors.grey[400]
                                              : Colors.grey[600],
                                        ),
                                      ),
                                      6.wGap,
                                      Text(
                                        "•",
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: isDark
                                              ? Colors.grey[600]
                                              : Colors.grey[400],
                                        ),
                                      ),
                                      6.wGap,
                                      Text(
                                        exp.isCash ? "Cash" : "Bank",
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: isDark
                                              ? Colors.grey[400]
                                              : Colors.grey[600],
                                        ),
                                      ),
                                      if (isItemExcluded && !isCatExcluded) ...[
                                        6.wGap,
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 6,
                                            vertical: 1,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.orangeAccent
                                                .withValues(alpha: 0.15),
                                            borderRadius: BorderRadius.circular(
                                              4,
                                            ),
                                          ),
                                          child: const Text(
                                            "One-off Excluded",
                                            style: TextStyle(
                                              fontSize: 9,
                                              fontWeight: FontWeight.w700,
                                              color: Colors.orangeAccent,
                                            ),
                                          ),
                                        ),
                                      ],
                                      if (isCatExcluded) ...[
                                        6.wGap,
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 6,
                                            vertical: 1,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.grey.withValues(
                                              alpha: 0.15,
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              4,
                                            ),
                                          ),
                                          child: const Text(
                                            "Cat. Excluded",
                                            style: TextStyle(
                                              fontSize: 9,
                                              fontWeight: FontWeight.w600,
                                              color: Colors.grey,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ],
                              ),
                            ),

                            // Amount
                            Text(
                              '-Rs ${exp.amount.toCurrency}',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: isExcluded
                                    ? (isDark
                                          ? Colors.grey[600]
                                          : Colors.grey[400])
                                    : (isDark
                                          ? const Color(0xffF87171)
                                          : const Color(0xffDC2626)),
                                decoration: isExcluded
                                    ? TextDecoration.lineThrough
                                    : null,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
                30.hGap,
              ],
            ],
          );
        },
      ),
    );
  }
}
