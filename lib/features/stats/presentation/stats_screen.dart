import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:habitly/core/constants/app_colors.dart';
import 'package:habitly/core/constants/fonts.dart';
import 'package:habitly/core/utils/date_helpers.dart';
import 'package:habitly/core/widgets/my_text_widget.dart';
import 'package:habitly/core/widgets/segmented_pill.dart';
import 'package:habitly/features/home/cubit/habits_cubit.dart';
import 'package:habitly/features/home/data/model/habits.dart';
import 'package:habitly/features/stats/presentation/widgets/habit_bar_chart.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';


class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}
class _ChartData {
  const _ChartData(this.labels, this.values, this.perBar);
  final List<String> labels;
  final List<double> values;
  final int perBar; // the most habits that could be done in one bar
}

class _StatsScreenState extends State<StatsScreen> {
  int _period = 0; // 0 = Week, 1 = Month

  _ChartData _compute(List<Habit> habits) {
    final today = dateOnly(DateTime.now());

    if (_period == 0) {
      // The last 7 days, ending today.
      final days = [for (var i = 6; i >= 0; i--) addDays(today, -i)];
      return _ChartData(
        [for (final d in days) DateFormat('E').format(d).substring(0, 1)],
        [
          for (final d in days)
            habits.where((h) => h.isDoneOn(d)).length.toDouble(),
        ],
        habits.length,
      );
    }

    // The last 4 weeks, in blocks of 7 days ending today.
    final values = <double>[];
    for (var w = 0; w < 4; w++) {
      final start = addDays(today, -(27 - w * 7));
      var count = 0;
      for (var d = 0; d < 7; d++) {
        final day = addDays(start, d);
        count += habits.where((h) => h.isDoneOn(day)).length;
      }
      values.add(count.toDouble());
    }
    return _ChartData(
      const ['W1', 'W2', 'W3', 'W4'],
      values,
      habits.length * 7,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<HabitsCubit, HabitsState>(
          builder: (context, state) {
            if (state.status == HabitsStatus.loading) {
              return const Center(
                child: CircularProgressIndicator(color: AppColors.gold),
              );
            }

            final habits = state.habits;
            final data = _compute(habits);
            final total = data.values.fold<double>(0, (s, v) => s + v);
            final possible = data.values.length * data.perBar;
            final rate = possible == 0 ? 0 : (total / possible * 100).round();
            final bestStreak = habits.fold<int>(
              0,
              (best, h) => h.bestStreak > best ? h.bestStreak : best,
            );

            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  MyText(
                    text: 'Your progress',
                    style: TextStyle(
                      fontSize: 32,
                      fontFamily: Appfonts.playFairFont,
                      color: AppColors.ivory,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),
                  SegmentedPill(
                    options: const ['Week', 'Month'],
                    selectedIndex: _period,
                    onChanged: (i) => setState(() => _period = i),
                  ),
                  const SizedBox(height: 16),
                  if (habits.isEmpty)
                    _NoStats()
                  else ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          MyText(
                            text: 'Habits completed',
                            style: TextStyle(
                              fontSize: 18,
                              fontFamily: Appfonts.playFairFont,
                              color: AppColors.ivory,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          MyText(
                            text: _period == 0 ? 'Last 7 days' : 'Last 4 weeks',
                            style: TextStyle(
                              fontSize: 13,
                              fontFamily: Appfonts.interFont,
                              color: AppColors.muted,
                            ),
                          ),
                          const SizedBox(height: 20),
                          HabitsBarChart(
                            labels: data.labels,
                            values: data.values,
                            maxY: data.perBar.toDouble() + 1,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      spacing: 12,
                      children: [
                        Expanded(
                          child: _StatCard(
                            value: '$rate%',
                            label: 'Completion rate',
                          ),
                        ),
                        Expanded(
                          child: _StatCard(
                            value: '$bestStreak',
                            label: 'Best streak',
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _NoStats extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: MyText(
        text: 'Add a habit and check it off to see your progress here.',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 14,
          fontFamily: Appfonts.interFont,
          color: AppColors.muted,
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MyText(
            text: value,
            style: TextStyle(
              fontSize: 30,
              fontFamily: Appfonts.playFairFont,
              color: AppColors.gold,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 2),
          MyText(
            text: label,
            style: TextStyle(
              fontSize: 13,
              fontFamily: Appfonts.interFont,
              color: AppColors.muted,
            ),
          ),
        ],
      ),
    );
  }
}