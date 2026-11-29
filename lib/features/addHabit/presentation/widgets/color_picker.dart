import 'package:habitly/core/constants/app_colors.dart';
import 'package:material_ui/material_ui.dart';

class HabitColors {
  static const all = [
    AppColors.gold,
    Color(0xFF9D96FF),
    Color(0xFF2EC4B6),
    Color(0xFFF29AAE),
  ];
}

class ColorPicker extends StatelessWidget {
  const ColorPicker({
    super.key,
    required this.selectedIndex,
    required this.onChanged,
  });

  final int selectedIndex;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 14,
      children: [
        for (var i = 0; i < HabitColors.all.length; i++)
          Semantics(
            button: true,
            selected: i == selectedIndex,
            label: 'Color ${i + 1}',
            child: GestureDetector(
              onTap: () => onChanged(i),
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: HabitColors.all[i],
                  shape: BoxShape.circle,
                  border: i == selectedIndex
                      ? Border.all(color: AppColors.ivory, width: 2.5)
                      : null,
                ),
                child: i == selectedIndex
                    ? const Icon(Icons.check_rounded,
                        color: AppColors.background, size: 22)
                    : null,
              ),
            ),
          ),
      ],
    );
  }
}