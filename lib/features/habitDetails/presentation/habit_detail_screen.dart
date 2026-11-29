import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:habitly/core/constants/app_colors.dart';
import 'package:habitly/core/constants/fonts.dart';
import 'package:habitly/core/widgets/app_bar_widget.dart';
import 'package:habitly/core/widgets/my_button_widget.dart';
import 'package:habitly/core/widgets/my_text_widget.dart';
import 'package:habitly/features/habitDetails/presentation/widgets/month_calender.dart';
import 'package:habitly/features/home/cubit/habits_cubit.dart';
import 'package:habitly/features/home/data/model/habits.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

class HabitDetailScreen extends StatelessWidget {
  const HabitDetailScreen({super.key, required this.habitId});

  final String habitId;

  Future<void> _confirmDelete(BuildContext context, Habit habit) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text('Delete ${habit.name}?'),
        content: const Text('Its streak and history will be removed.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text(
              'Delete',
              style: TextStyle(color: Color(0xFFF2A6A0)),
            ),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    final cubit = context.read<HabitsCubit>();
    context.pop();
    cubit.delete(habit.id);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HabitsCubit, HabitsState>(
      builder: (context, state) {
        final habit = state.habits.where((h) => h.id == habitId).firstOrNull;
        if (habit == null) return const Scaffold(); // deleted or still loading

        final now = DateTime.now();
        final month = DateTime(now.year, now.month);
        final streak = habit.streak;

        return Scaffold(
          appBar: MyAppBar(
            actions: [
              IconButton(
                tooltip: 'Delete habit',
                onPressed: () => _confirmDelete(context, habit),
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  color: AppColors.muted,
                ),
              ),
            ],
          ),
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              child: Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          MyText(
                            text: habit.name,
                            style: TextStyle(
                              fontSize: 32,
                              fontFamily: Appfonts.playFairFont,
                              color: AppColors.ivory,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 20),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: AppColors.gold.withValues(alpha: 0.4),
                              ),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      MyText(
                                        text: 'CURRENT STREAK',
                                        style: TextStyle(
                                          fontSize: 11,
                                          letterSpacing: 1.4,
                                          fontFamily: Appfonts.interFont,
                                          color: AppColors.muted,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      MyText(
                                        text:
                                            '$streak ${streak == 1 ? 'day' : 'days'}',
                                        style: TextStyle(
                                          fontSize: 48,
                                          fontFamily: Appfonts.playFairFont,
                                          color: AppColors.gold,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                MyText(
                                  text: 'Best · ${habit.bestStreak} days',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontFamily: Appfonts.interFont,
                                    color: AppColors.muted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                MyText(
                                  text: DateFormat('MMMM yyyy').format(month),
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontFamily: Appfonts.playFairFont,
                                    color: AppColors.ivory,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 14),
                                MonthCalendar(
                                  month: month,
                                  completed: habit.completedDates,
                                  doneColor: habit.color,
                                  onDayTap: (day) => context
                                      .read<HabitsCubit>()
                                      .toggle(habit.id, day),
                                ),
                                const SizedBox(height: 12),
                                MyText(
                                  text: 'Tap a day to mark or unmark it.',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontFamily: Appfonts.interFont,
                                    color: AppColors.muted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  AppButton(
                    text: 'Edit habit',
                    textColor: AppColors.ivory,
                    backgroundColor: AppColors.surface,
                    onPressed: () => context.push('/edit-habit/${habit.id}'),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
