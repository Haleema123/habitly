import 'package:habitly/core/constants/app_colors.dart';
import 'package:habitly/core/constants/fonts.dart';
import 'package:material_ui/material_ui.dart';

class ReminderRow extends StatelessWidget {
  const ReminderRow({super.key, required this.time, required this.onChanged});

  final TimeOfDay? time; // null means the reminder is off
  final ValueChanged<TimeOfDay?> onChanged;

  Future<void> _pick(BuildContext context) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: time ?? const TimeOfDay(hour: 8, minute: 0),
    );
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: AppColors.border),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: time == null ? null : () => _pick(context),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Reminder',
                      style: TextStyle(
                        fontSize: 16,
                        fontFamily: Appfonts.interFont,
                        color: AppColors.ivory,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      time == null ? 'Off' : time!.format(context),
                      style: TextStyle(
                        fontSize: 13,
                        fontFamily: Appfonts.interFont,
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
              Switch(
                value: time != null,
                onChanged: (on) => on ? _pick(context) : onChanged(null),
                activeThumbColor: AppColors.background,
                activeTrackColor: AppColors.gold,
                inactiveThumbColor: AppColors.muted,
                inactiveTrackColor: AppColors.surfaceAlt,
                trackOutlineColor:
                    const WidgetStatePropertyAll(Colors.transparent),
              ),
            ],
          ),
        ),
      ),
    );
  }
}