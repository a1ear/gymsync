import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../data/models.dart';
import 'common.dart';

/// Weight over time. Needs two weigh-ins to draw a trend.
class WeightChart extends StatelessWidget {
  const WeightChart({super.key, required this.points});

  final List<Measurement> points;

  @override
  Widget build(BuildContext context) {
    if (points.length < 2) {
      return const Text('Needs at least two weigh-ins to draw a trend.');
    }
    final color = Theme.of(context).colorScheme.primary;
    final first = points.first;
    final last = points.last;
    final change = last.weightKg - first.weightKg;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 180,
          child: LineChart(LineChartData(
            gridData: const FlGridData(show: false),
            borderData: FlBorderData(show: false),
            titlesData: const FlTitlesData(
              topTitles: AxisTitles(),
              rightTitles: AxisTitles(),
              bottomTitles: AxisTitles(),
              leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 40)),
            ),
            lineBarsData: [
              LineChartBarData(
                spots: [
                  for (final p in points) FlSpot(p.measuredOn.difference(first.measuredOn).inDays.toDouble(), p.weightKg),
                ],
                color: color,
                barWidth: 2.5,
                dotData: const FlDotData(show: true),
              ),
            ],
          )),
        ),
        const SizedBox(height: 8),
        Text(
          '${last.weightKg} kg now, '
          '${change == 0 ? 'no change' : '${change > 0 ? '+' : ''}${change.toStringAsFixed(1)} kg'} '
          'since ${dateFmt.format(first.measuredOn)}',
        ),
      ],
    );
  }
}

/// Workouts logged per week, for the last [weeks] weeks ending this week.
class WorkoutsPerWeekChart extends StatelessWidget {
  const WorkoutsPerWeekChart({super.key, required this.logs, this.weeks = 8});

  final List<WorkoutLog> logs;
  final int weeks;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final counts = List<int>.generate(weeks, (i) {
      final end = today.subtract(Duration(days: (weeks - 1 - i) * 7));
      final start = end.subtract(const Duration(days: 6));
      return logs.where((l) => !l.performedOn.isBefore(start) && !l.performedOn.isAfter(end)).length;
    });
    final color = Theme.of(context).colorScheme.primary;
    return SizedBox(
      height: 160,
      child: BarChart(BarChartData(
        gridData: const FlGridData(show: false),
        borderData: FlBorderData(show: false),
        titlesData: const FlTitlesData(
          topTitles: AxisTitles(),
          rightTitles: AxisTitles(),
          bottomTitles: AxisTitles(),
          leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 28, interval: 1)),
        ),
        barGroups: [
          for (var i = 0; i < counts.length; i++)
            BarChartGroupData(x: i, barRods: [
              BarChartRodData(toY: counts[i].toDouble(), color: color, width: 16, borderRadius: BorderRadius.circular(4)),
            ]),
        ],
      )),
    );
  }
}

/// Both charts plus the workout list, for a member's own stats or a coach
/// looking at one member.
class ProgressView extends StatelessWidget {
  const ProgressView({super.key, required this.measurements, required this.logs});

  final List<Measurement> measurements;
  final List<WorkoutLog> logs;

  @override
  Widget build(BuildContext context) {
    final heading = Theme.of(context).textTheme.titleMedium;
    Widget panel(String title, Widget child) => Card(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 20, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [Text(title, style: heading), const SizedBox(height: 16), child],
            ),
          ),
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        panel('Weight', WeightChart(points: measurements)),
        panel('Workouts per week · last 8 weeks', WorkoutsPerWeekChart(logs: logs)),
      ],
    );
  }
}
