import 'package:equatable/equatable.dart';
import 'package:habitly/core/constants/app_colors.dart';
import 'package:habitly/core/utils/date_helpers.dart';
import 'package:habitly/core/utils/habit_icons.dart';
import 'package:material_ui/material_ui.dart';

class Habit extends Equatable {
  const Habit({
    required this.id,
    required this.name,
    required this.detail,
    required this.icon,
    this.color = AppColors.gold,
    this.reminder,
    this.completedDates = const {},
  });

  final String id;
  final String name;
  final String detail;
  final IconData icon;
  final Color color;
  final TimeOfDay? reminder;
  final Set<DateTime> completedDates; // date-only values

  bool isDoneOn(DateTime day) => completedDates.contains(dateOnly(day));

  bool get isDone => isDoneOn(DateTime.now());

  int get streak {
    var day = dateOnly(DateTime.now());
    if (!completedDates.contains(day)) day = addDays(day, -1);
    var count = 0;
    while (completedDates.contains(day)) {
      count++;
      day = addDays(day, -1);
    }
    return count;
  }

  int get bestStreak {
    if (completedDates.isEmpty) return 0;
    final sorted = completedDates.toList()..sort();
    var best = 1;
    var run = 1;
    for (var i = 1; i < sorted.length; i++) {
      run = sorted[i] == addDays(sorted[i - 1], 1) ? run + 1 : 1;
      if (run > best) best = run;
    }
    return best;
  }

  Habit copyWith({
    String? name,
    String? detail,
    IconData? icon,
    Color? color,
    TimeOfDay? reminder,
    bool clearReminder = false,
    Set<DateTime>? completedDates,
  }) =>
      Habit(
        id: id,
        name: name ?? this.name,
        detail: detail ?? this.detail,
        icon: icon ?? this.icon,
        color: color ?? this.color,
        reminder: clearReminder ? null : (reminder ?? this.reminder),
        completedDates: completedDates ?? this.completedDates,
      );

  /// Habit -> a map Firestore can store.
  Map<String, dynamic> toMap() => {
        'name': name,
        'detail': detail,
        'iconKey': HabitIcons.keyOf(icon),
        'colorValue': color.toARGB32(),
        'reminderHour': reminder?.hour,
        'reminderMinute': reminder?.minute,
        'completedDates': (completedDates.map(dateKey).toList()..sort()),
      };

  /// A Firestore document -> Habit. Missing fields get safe defaults.
  factory Habit.fromMap(String id, Map<String, dynamic> map) {
    final hour = map['reminderHour'] as int?;
    final minute = map['reminderMinute'] as int?;
    return Habit(
      id: id,
      name: map['name'] as String? ?? '',
      detail: map['detail'] as String? ?? 'Daily',
      icon: HabitIcons.fromKey(map['iconKey'] as String?),
      color: Color(map['colorValue'] as int? ?? AppColors.gold.toARGB32()),
      reminder: (hour != null && minute != null)
          ? TimeOfDay(hour: hour, minute: minute)
          : null,
      completedDates: {
        for (final k in (map['completedDates'] as List<dynamic>? ?? const []))
          parseDateKey(k as String),
      },
    );
  }

  @override
  List<Object?> get props =>
      [id, name, detail, icon, color, reminder, completedDates];
}