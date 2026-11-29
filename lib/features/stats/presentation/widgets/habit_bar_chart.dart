import 'package:fl_chart/fl_chart.dart';
import 'package:habitly/core/constants/app_colors.dart';
import 'package:habitly/core/constants/fonts.dart';
import 'package:material_ui/material_ui.dart';

class HabitsBarChart extends StatelessWidget {
  const HabitsBarChart({
    super.key,
    required this.labels,
    required this.values,
    required this.maxY,
  });

  final List<String> labels;
  final List<double> values;
  final double maxY;

  @override
  Widget build(BuildContext context) {
    final maxValue = values.reduce((a, b) => a > b ? a : b);
    final best = maxValue == 0 ? -1 : values.indexOf(maxValue);
    final noAxis = AxisTitles(sideTitles: SideTitles(showTitles: false));

    return Semantics(
      label: best < 0
    ? 'Bar chart of habits completed. No habits completed yet.'
    : 'Bar chart of habits completed. '
        'Best: ${labels[best]} with ${values[best].toInt()}.',
      child: SizedBox(
        height: 180,
        child: BarChart(
          BarChartData(
            maxY: maxY,
            alignment: BarChartAlignment.spaceAround,
            gridData: FlGridData(show: false),
            borderData: FlBorderData(show: false),
            barTouchData: BarTouchData(enabled: false),
            titlesData: FlTitlesData(
              leftTitles: noAxis,
              topTitles: noAxis,
              rightTitles: noAxis,
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 32,
                  getTitlesWidget: (value, meta) => Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Text(
                      labels[value.toInt()],
                      style: TextStyle(
                        fontSize: 13,
                        fontFamily: Appfonts.interFont,
                        color: AppColors.muted,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            barGroups: [
              for (var i = 0; i < values.length; i++)
                BarChartGroupData(
                  x: i,
                  barRods: [
                    BarChartRodData(
                      toY: values[i],
                      width: values.length > 5 ? 24 : 40,
                      color: i == best ? AppColors.gold : AppColors.outline,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
