import 'package:expense_tracker_flutter/constants/app_color.dart';
import 'package:expense_tracker_flutter/extension/sizebox_extension.dart';
import 'package:expense_tracker_flutter/features/expense/provider/nepali_cycle_provider.dart';
import 'package:expense_tracker_flutter/features/settings/controller/settings_controller.dart';
import 'package:expense_tracker_flutter/utils/expense_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

class NepaliMonthPickerDialog extends ConsumerStatefulWidget {
  const NepaliMonthPickerDialog({super.key});

  @override
  ConsumerState<NepaliMonthPickerDialog> createState() =>
      _NepaliMonthPickerDialogState();
}

class _NepaliMonthPickerDialogState
    extends ConsumerState<NepaliMonthPickerDialog> {
  late int _selectedYear;

  static const List<Map<String, String>> nepaliMonths = [
    {'en': 'Baisakh', 'np': 'बैशाख'},
    {'en': 'Jestha', 'np': 'जेठ'},
    {'en': 'Ashadh', 'np': 'असार'},
    {'en': 'Shrawan', 'np': 'साउन'},
    {'en': 'Bhadra', 'np': 'भदौ'},
    {'en': 'Ashwin', 'np': 'असोज'},
    {'en': 'Kartik', 'np': 'कार्तिक'},
    {'en': 'Mangsir', 'np': 'मंसिर'},
    {'en': 'Poush', 'np': 'पुस'},
    {'en': 'Magh', 'np': 'माघ'},
    {'en': 'Falgun', 'np': 'फागुन'},
    {'en': 'Chaitra', 'np': 'चैत'},
  ];

  @override
  void initState() {
    super.initState();
    _selectedYear = ref.read(nepaliCycleProvider).year;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final activeCycle = ref.watch(nepaliCycleProvider);
    final settings = ref.watch(settingsControllerProvider).value;
    final startDay = settings?.billingStartDay ?? 7;
    final endDay = settings?.billingEndDay;
    final currentNepaliCycle = ExpenseUtils.getNepaliBillingCycle(
      startDay: startDay,
      endDay: endDay,
    );

    final endDayLabel = endDay != null
        ? 'Day $endDay'
        : (startDay == 1 ? 'End of Month' : 'Day ${startDay - 1}');

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      backgroundColor: theme.cardColor,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 480, maxHeight: 600),
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with Title & Close
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Select Salary Cycle',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                    2.hGap,
                    Text(
                      'Cycle: Day $startDay → $endDayLabel of Nepali month',
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark ? Colors.grey[400] : Colors.grey[600],
                      ),
                    ),
                  ],
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded),
                  color: isDark ? Colors.grey[400] : Colors.grey[600],
                ),
              ],
            ),

            16.hGap,

            // Year Selector Bar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0xff1E293B)
                    : const Color(0xffF1F5F9),
                borderRadius: BorderRadius.circular(16),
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
                    color: isDark ? Colors.white70 : Colors.black87,
                    onPressed: () {
                      setState(() {
                        _selectedYear--;
                      });
                    },
                  ),
                  Row(
                    children: [
                      Icon(
                        Icons.calendar_month_rounded,
                        size: 20,
                        color: AppColor.primary,
                      ),
                      8.wGap,
                      Text(
                        '$_selectedYear BS',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : Colors.black87,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.chevron_right_rounded, size: 28),
                    color: isDark ? Colors.white70 : Colors.black87,
                    onPressed: () {
                      setState(() {
                        _selectedYear++;
                      });
                    },
                  ),
                ],
              ),
            ),

            16.hGap,

            // 12 Months Grid
            Expanded(
              child: GridView.builder(
                physics: const BouncingScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: 1.35,
                ),
                itemCount: 12,
                itemBuilder: (context, index) {
                  final monthNum = index + 1;
                  final monthInfo = nepaliMonths[index];
                  final isSelected =
                      activeCycle.year == _selectedYear &&
                      activeCycle.month == monthNum;
                  final isCurrent =
                      currentNepaliCycle.start.year == _selectedYear &&
                      currentNepaliCycle.start.month == monthNum;

                  return InkWell(
                    onTap: () {
                      HapticFeedback.selectionClick();
                      ref
                          .read(nepaliCycleProvider.notifier)
                          .selectMonth(_selectedYear, monthNum);
                      Navigator.pop(context);
                    },
                    borderRadius: BorderRadius.circular(16),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColor.primary
                            : (isCurrent
                                  ? AppColor.primary.withValues(alpha: 0.12)
                                  : (isDark
                                        ? const Color(0xff1E293B)
                                        : Colors.white)),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isSelected
                              ? AppColor.primary
                              : (isCurrent
                                    ? AppColor.primary
                                    : (isDark
                                          ? const Color(0xff334155)
                                          : const Color(0xffE2E8F0))),
                          width: isSelected || isCurrent ? 1.5 : 1.0,
                        ),
                        boxShadow: isSelected
                            ? [
                                BoxShadow(
                                  color: AppColor.primary.withValues(
                                    alpha: 0.3,
                                  ),
                                  blurRadius: 8,
                                  offset: const Offset(0, 3),
                                ),
                              ]
                            : null,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            monthInfo['en']!,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: isSelected
                                  ? Colors.white
                                  : (isDark ? Colors.white : Colors.black87),
                            ),
                          ),
                          2.hGap,
                          Text(
                            monthInfo['np']!,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: isSelected
                                  ? Colors.white.withValues(alpha: 0.85)
                                  : (isDark
                                        ? Colors.grey[400]
                                        : Colors.grey[600]),
                            ),
                          ),
                          if (isCurrent && !isSelected) ...[
                            2.hGap,
                            Text(
                              'Current',
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w700,
                                color: AppColor.primary,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            12.hGap,

            // Bottom action: Current Cycle shortcut
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  HapticFeedback.selectionClick();
                  ref
                      .read(nepaliCycleProvider.notifier)
                      .resetToCurrent(startDay, endDay);
                  Navigator.pop(context);
                },
                icon: const Icon(Icons.restore_rounded, size: 18),
                label: const Text('Reset to Current Salary Cycle'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColor.primary,
                  side: BorderSide(color: AppColor.primary),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
