import 'package:habitly/core/constants/app_colors.dart';
import 'package:habitly/core/constants/fonts.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

class MonthCalendar extends StatelessWidget {
  const MonthCalendar({
    super.key,
    required this.month,
    required this.completed,
    required this.doneColor,
    this.onDayTap,
  });

  final ValueChanged<DateTime>? onDayTap;
  final DateTime month; // any date inside the month to show
  final Set<DateTime> completed; // date-only values
  final Color doneColor;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final offset =
        DateTime(month.year, month.month, 1).weekday - 1; // Monday first

    Widget cell(int day) {
      final date = DateTime(month.year, month.month, day);
      final isDone = completed.contains(date);
      final isToday = date == today;
      final isFuture = date.isAfter(today);

      return Semantics(
        label:
            '${DateFormat('d MMMM').format(date)}, '
            '${isDone
                ? 'completed'
                : isFuture
                ? 'upcoming'
                : 'missed'}',
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: isFuture || onDayTap == null ? null : () => onDayTap!(date),
          child: Container(
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isDone
                  ? doneColor
                  : isFuture
                  ? AppColors.surface
                  : AppColors.surfaceAlt,
              borderRadius: BorderRadius.circular(10),
              border: isToday
                  ? Border.all(color: AppColors.ivory, width: 1.5)
                  : isFuture
                  ? Border.all(color: AppColors.border)
                  : null,
            ),
            child: Text(
              '$day',
              style: TextStyle(
                fontSize: 13,
                fontFamily: Appfonts.interFont,
                fontWeight: FontWeight.w600,
                color: isDone ? AppColors.background : AppColors.muted,
              ),
            ),
          ),
        ),
      );
    }

    return Column(
      children: [
        Row(
          spacing: 8,
          children: [
            for (final d in const ['M', 'T', 'W', 'T', 'F', 'S', 'S'])
              Expanded(
                child: Center(
                  child: Text(
                    d,
                    style: TextStyle(
                      fontSize: 12,
                      fontFamily: Appfonts.interFont,
                      color: AppColors.muted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),
        GridView.count(
          crossAxisCount: 7,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          children: [
            for (var i = 0; i < offset; i++) const SizedBox.shrink(),
            for (var d = 1; d <= daysInMonth; d++) cell(d),
          ],
        ),
      ],
    );
  }
}
