import 'package:expense_tracker_flutter/constants/app_color.dart';
import 'package:expense_tracker_flutter/extension/num_extension.dart';
import 'package:expense_tracker_flutter/extension/sizebox_extension.dart';
import 'package:expense_tracker_flutter/extension/string_extension.dart';
import 'package:expense_tracker_flutter/features/settings/controller/settings_controller.dart';
import 'package:expense_tracker_flutter/models/expense_model.dart';
import 'package:expense_tracker_flutter/snackbar/snackbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

class CategoryExclusionCalculatorDialog extends ConsumerStatefulWidget {
  final List<Expense> expenses;
  final String title;

  const CategoryExclusionCalculatorDialog({
    super.key,
    required this.expenses,
    this.title = 'Frequent Expense Calculator',
  });

  @override
  ConsumerState<CategoryExclusionCalculatorDialog> createState() =>
      _CategoryExclusionCalculatorDialogState();
}

class _CategoryExclusionCalculatorDialogState
    extends ConsumerState<CategoryExclusionCalculatorDialog> {
  late Set<String> _excludedCategories;

  @override
  void initState() {
    super.initState();
    final currentDefaults =
        ref.read(settingsControllerProvider).value?.excludedCategories ?? [];
    _excludedCategories = Set<String>.from(currentDefaults);
  }

  void _toggleCategory(String category) {
    HapticFeedback.selectionClick();
    setState(() {
      if (_excludedCategories.contains(category)) {
        _excludedCategories.remove(category);
      } else {
        _excludedCategories.add(category);
      }
    });
  }

  void _selectAll() {
    HapticFeedback.selectionClick();
    setState(() {
      _excludedCategories.clear();
    });
  }

  Future<void> _saveAsDefault() async {
    HapticFeedback.mediumImpact();
    await ref
        .read(settingsControllerProvider.notifier)
        .updateExcludedCategories(_excludedCategories.toList());
    showSnackBar(
      message: 'Default excluded categories updated!',
      type: SnackBarTypes.Success,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    // 1. Group expenses by category
    final Map<String, int> categoryTotals = {};
    for (final exp in widget.expenses) {
      final cat = exp.category.toLowerCase().trim();
      if (cat == 'saving' || cat == 'savings') continue;
      categoryTotals[cat] = (categoryTotals[cat] ?? 0) + exp.amount;
    }

    final sortedCategories = categoryTotals.keys.toList()
      ..sort(
        (a, b) => (categoryTotals[b] ?? 0).compareTo(categoryTotals[a] ?? 0),
      );

    final totalExpense = categoryTotals.values.fold<int>(
      0,
      (sum, val) => sum + val,
    );

    final excludedAmount = sortedCategories
        .where((cat) => _excludedCategories.contains(cat))
        .fold<int>(0, (sum, cat) => sum + (categoryTotals[cat] ?? 0));

    final frequentAmount = (totalExpense - excludedAmount).clamp(
      0,
      totalExpense,
    );
    final frequentPercent = totalExpense > 0
        ? (frequentAmount / totalExpense)
        : 0.0;

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      backgroundColor: theme.cardColor,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 500, maxHeight: 680),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.title,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : Colors.black87,
                        ),
                      ),
                      2.hGap,
                      Text(
                        'Exclude one-off items to see core living expenses',
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark ? Colors.grey[400] : Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded),
                  color: isDark ? Colors.grey[400] : Colors.grey[600],
                ),
              ],
            ),

            16.hGap,

            // Calculation Summary Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: isDark
                      ? [const Color(0xff1E293B), const Color(0xff0F172A)]
                      : [const Color(0xffF0FDF4), const Color(0xffDCFCE7)],
                ),
                borderRadius: BorderRadius.circular(20),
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
                        'FREQUENT / LIVING EXPENSE',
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
                          '${(frequentPercent * 100).toStringAsFixed(0)}% of total',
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
                      fontSize: 26,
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
                  12.hGap,
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Total Spending',
                            style: TextStyle(
                              fontSize: 11,
                              color: isDark
                                  ? Colors.grey[400]
                                  : Colors.grey[600],
                            ),
                          ),
                          Text(
                            'Rs ${totalExpense.toCurrency}',
                            style: TextStyle(
                              fontSize: 13,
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
                            'Excluded One-off',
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
                              fontSize: 13,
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

            16.hGap,

            // Categories Section Title and Toggle Controls
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'CATEGORIES (${sortedCategories.length})',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.1,
                    color: isDark ? Colors.grey[400] : Colors.grey[600],
                  ),
                ),
                TextButton(
                  onPressed: _selectAll,
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Text(
                    'Include All',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),

            8.hGap,

            // Categories List
            Expanded(
              child: sortedCategories.isEmpty
                  ? Center(
                      child: Text(
                        'No category expenses found',
                        style: TextStyle(
                          color: isDark ? Colors.grey[400] : Colors.grey[600],
                        ),
                      ),
                    )
                  : ListView.separated(
                      physics: const BouncingScrollPhysics(),
                      itemCount: sortedCategories.length,
                      separatorBuilder: (context, index) => 8.hGap,
                      itemBuilder: (context, index) {
                        final cat = sortedCategories[index];
                        final amount = categoryTotals[cat] ?? 0;
                        final isExcluded = _excludedCategories.contains(cat);

                        return InkWell(
                          onTap: () => _toggleCategory(cat),
                          borderRadius: BorderRadius.circular(14),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: isExcluded
                                  ? (isDark
                                        ? Colors.grey[900]?.withValues(
                                            alpha: 0.5,
                                          )
                                        : const Color(0xffF1F5F9))
                                  : (isDark
                                        ? const Color(0xff1E293B)
                                        : Colors.white),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: isExcluded
                                    ? (isDark
                                          ? Colors.grey[800]!
                                          : Colors.grey[300]!)
                                    : (isDark
                                          ? const Color(0xff334155)
                                          : const Color(0xffE2E8F0)),
                                width: isExcluded ? 1.0 : 1.2,
                              ),
                            ),
                            child: Row(
                              children: [
                                // Checkbox / Toggle indicator
                                Container(
                                  width: 22,
                                  height: 22,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: isExcluded
                                        ? Colors.transparent
                                        : AppColor.primary,
                                    border: Border.all(
                                      color: isExcluded
                                          ? (isDark
                                                ? Colors.grey[600]!
                                                : Colors.grey[400]!)
                                          : AppColor.primary,
                                      width: 2,
                                    ),
                                  ),
                                  child: isExcluded
                                      ? null
                                      : const Icon(
                                          Icons.check,
                                          size: 14,
                                          color: Colors.white,
                                        ),
                                ),

                                10.wGap,

                                // Category Image
                                Image.asset(
                                  cat.getIconPathByCategory,
                                  height: 22,
                                  width: 22,
                                ),

                                10.wGap,

                                // Category Name and Excluded Tag
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        cat.capitalize(),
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
                                      if (isExcluded)
                                        const Text(
                                          'Excluded (One-off)',
                                          style: TextStyle(
                                            fontSize: 10,
                                            color: Colors.orangeAccent,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),

                                // Amount
                                Text(
                                  'Rs ${amount.toCurrency}',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: isExcluded
                                        ? (isDark
                                              ? Colors.grey[600]
                                              : Colors.grey[400])
                                        : (isDark
                                              ? Colors.white
                                              : Colors.black87),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),

            16.hGap,

            // Bottom Buttons: Save as Default & Close
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _saveAsDefault,
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      side: BorderSide(color: AppColor.primary),
                    ),
                    child: Text(
                      'Save Defaults',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColor.primary,
                      ),
                    ),
                  ),
                ),
                12.wGap,
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColor.primary,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                    child: const Text(
                      'Done',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
