import 'package:go_router/go_router.dart';
import 'package:habitly/core/constants/app_colors.dart';
import 'package:habitly/core/constants/fonts.dart';
import 'package:habitly/core/widgets/app_snackbar_widget.dart';
import 'package:habitly/core/widgets/my_text_widget.dart';
import 'package:habitly/features/home/presentations/widgets/habit_card.dart';
import 'package:habitly/features/home/presentations/widgets/home_progress_card.dart';
import 'package:habitly/features/home/presentations/widgets/home_skeleton.dart';
import 'package:habitly/features/home/presentations/widgets/week_strip.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:habitly/core/utils/date_helpers.dart';
import 'package:habitly/features/home/cubit/habits_cubit.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/add-habit'),
        tooltip: 'Add habit',
        backgroundColor: AppColors.gold,
        foregroundColor: AppColors.background,
        elevation: 0,
        shape: const CircleBorder(),
        child: const Icon(Icons.add_rounded, size: 30),
      ),
      body: BlocListener<HabitsCubit, HabitsState>(
        listenWhen: (prev, curr) =>
            curr.message != null && prev.message != curr.message,
        listener: (context, state) => AppSnackBar.show(context, state.message!),
        child: SafeArea(
          child: BlocBuilder<HabitsCubit, HabitsState>(
            builder: (context, state) {
              if (state.status == HabitsStatus.loading) {
                return const HomeSkeleton();
              }
              final habits = state.habits;
              final done = habits.where((h) => h.isDone).length;
              final bestStreak = habits.fold<int>(
                0,
                (best, h) => h.bestStreak > best ? h.bestStreak : best,
              );
              final today = dateOnly(DateTime.now());
              final completedDays = {
                for (var i = -3; i <= 3; i++)
                  if (habits.isNotEmpty &&
                      habits.every((h) => h.isDoneOn(addDays(today, i))))
                    addDays(today, i),
              };

              return SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 88),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _HomeHeader(),
                    const SizedBox(height: 20),
                    ProgressCard(
                      done: done,
                      total: habits.length,
                      bestStreak: bestStreak,
                    ),
                    const SizedBox(height: 16),
                    WeekStrip(completed: completedDays),
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        MyText(
                          text: 'Today’s habits',
                          style: TextStyle(
                            fontSize: 20,
                            fontFamily: Appfonts.playFairFont,
                            color: AppColors.ivory,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        MyText(
                          text: '${habits.length} habits',
                          style: TextStyle(
                            fontSize: 13,
                            fontFamily: Appfonts.interFont,
                            color: AppColors.muted,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (habits.isEmpty)
                      const _EmptyHabits()
                    else
                      Column(
                        spacing: 10,
                        children: [
                          for (final habit in habits)
                            HabitCard(
                              habit: habit,
                              onToggle: () =>
                                  context.read<HabitsCubit>().toggle(habit.id),
                              onTap: () => context.push('/habit/${habit.id}'),
                            ),
                        ],
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _EmptyHabits extends StatelessWidget {
  const _EmptyHabits();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.auto_awesome_outlined,
            color: AppColors.gold,
            size: 36,
          ),
          const SizedBox(height: 12),
          MyText(
            text: 'No habits yet',
            style: TextStyle(
              fontSize: 20,
              fontFamily: Appfonts.playFairFont,
              color: AppColors.ivory,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          MyText(
            text: 'Tap the + button to add your first habit.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              fontFamily: Appfonts.interFont,
              color: AppColors.muted,
            ),
          ),
        ],
      ),
    );
  }
}

String _greeting() {
  final hour = DateTime.now().hour;
  if (hour >= 5 && hour < 12) return 'GOOD MORNING';
  if (hour >= 12 && hour < 17) return 'GOOD AFTERNOON';
  return 'GOOD EVENING';
}

class _HomeHeader extends StatelessWidget {
  const _HomeHeader();

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              MyText(
                text: _greeting(),
                style: TextStyle(
                  fontSize: 12,
                  letterSpacing: 1.6,
                  fontFamily: Appfonts.interFont,
                  color: AppColors.muted,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              MyText(
                text: 'Your day',
                style: TextStyle(
                  fontSize: 32,
                  fontFamily: Appfonts.playFairFont,
                  color: AppColors.ivory,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        // Container(
        //   width: 44,
        //   height: 44,
        //   decoration: BoxDecoration(
        //     color: AppColors.surface,
        //     shape: BoxShape.circle,
        //     border: Border.all(color: AppColors.border),
        //   ),
        //   child: IconButton(
        //     onPressed: () {},
        //     tooltip: 'Notifications',
        //     icon: const Icon(
        //       Icons.notifications_none_rounded,
        //       color: AppColors.ivory,
        //       size: 22,
        //     ),
        //   ),
        // ),
      ],
    );
  }
}
