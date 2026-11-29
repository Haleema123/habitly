import 'package:habitly/core/constants/app_colors.dart';
import 'package:habitly/core/constants/fonts.dart';
import 'package:habitly/core/widgets/my_text_widget.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

class WeekStrip extends StatefulWidget {
  const WeekStrip({super.key, this.completed = const {}, this.onSelected});

  /// Days (date only, no time) on which the user completed their habits.
  final Set<DateTime> completed;
  final ValueChanged<DateTime>? onSelected;

  @override
  State<WeekStrip> createState() => _WeekStripState();
}

class _WeekStripState extends State<WeekStrip> {
  late final DateTime _today;
  late DateTime _selected;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _today = DateTime(now.year, now.month, now.day);
    _selected = _today;
  }

  @override
  Widget build(BuildContext context) {
    // 3 days before today, today, 3 days after
    final days = List.generate(
      7,
      (i) => DateTime(_today.year, _today.month, _today.day + i - 3),
    );

    return Row(
      spacing: 8,
      children: [
        for (final day in days)
          Expanded(child: _DayPill(
            day: day,
            isSelected: day == _selected,
            isDone: widget.completed.contains(day),
            onTap: () {
              setState(() => _selected = day);
              widget.onSelected?.call(day);
            },
          )),
      ],
    );
  }
}

class _DayPill extends StatelessWidget {
  const _DayPill({
    required this.day,
    required this.isSelected,
    required this.isDone,
    required this.onTap,
  });

  final DateTime day;
  final bool isSelected;
  final bool isDone;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textColor = isSelected ? AppColors.background : AppColors.ivory;
    final dotColor = isSelected
        ? AppColors.background
        : isDone
            ? AppColors.gold
            : Colors.transparent;

    return Semantics(
      button: true,
      selected: isSelected,
      label: DateFormat('EEEE d MMMM').format(day),
      child: Material(
        color: isSelected ? AppColors.gold : AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(
            color: isSelected ? AppColors.gold : AppColors.border,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: onTap,
          child: SizedBox(
            height: 68,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                MyText(
                  text: DateFormat('E').format(day).substring(0, 1),
                  style: TextStyle(
                    fontSize: 11,
                    fontFamily: Appfonts.interFont,
                    color: textColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                MyText(
                  text: '${day.day}',
                  style: TextStyle(
                    fontSize: 17,
                    fontFamily: Appfonts.interFont,
                    color: textColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  width: 5,
                  height: 5,
                  decoration:
                      BoxDecoration(color: dotColor, shape: BoxShape.circle),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}