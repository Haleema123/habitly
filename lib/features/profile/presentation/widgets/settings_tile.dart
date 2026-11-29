
import 'package:habitly/core/constants/app_colors.dart';
import 'package:habitly/core/constants/fonts.dart';
import 'package:material_ui/material_ui.dart';

class SettingsTile extends StatelessWidget {
  final String title;
  final String? subtitle;
  final String? trailingText;
  final bool? switchValue;
  final ValueChanged<bool>? onSwitchChanged;
  final VoidCallback? onTap;
  final IconData? icon;

  const SettingsTile({
    super.key,
    required this.title,
    this.subtitle,
    this.trailingText,
    this.switchValue,
    this.onSwitchChanged,
    this.onTap,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap:
          onTap ??
          (switchValue != null
              ? () => onSwitchChanged?.call(!switchValue!)
              : null),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            if (icon != null) ...[
              Icon(icon, color: AppColors.gold, size: 22),
              const SizedBox(width: 12),
            ],

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: AppColors.ivory,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      fontFamily: Appfonts.interFont,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      subtitle!,
                      style: const TextStyle(
                        color: AppColors.muted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ],
              ),
            ),

            if (switchValue != null)
              Switch.adaptive(
                value: switchValue!,
                onChanged: onSwitchChanged,
                activeTrackColor: AppColors.gold,
              )
            else if (trailingText != null)
              Text(
                trailingText!,
                style: const TextStyle(
                  color: AppColors.gold,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              )
            else
              const Icon(Icons.chevron_right, color: AppColors.muted),
          ],
        ),
      ),
    );
  }
}
