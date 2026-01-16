import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../providers/habit_provider.dart';
import '../services/database_service.dart';

class AnalyticsWidget extends StatefulWidget {
  const AnalyticsWidget({super.key});

  @override
  State<AnalyticsWidget> createState() => _AnalyticsWidgetState();
}

class _AnalyticsWidgetState extends State<AnalyticsWidget> {
  final DatabaseService _dbService = DatabaseService();
  Map<String, List<Map<String, dynamic>>> _completionData = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadAnalytics();
    });
  }

  Future<void> _loadAnalytics() async {
    final habitProvider = Provider.of<HabitProvider>(context, listen: false);
    final habits = habitProvider.activeHabits;
    
    final Map<String, List<Map<String, dynamic>>> data = {};
    for (var habit in habits) {
      final completions = await _dbService.getHabitCompletions(habit.id, days: 7);
      data[habit.id] = completions;
    }
    
    if (mounted) {
      setState(() {
        _completionData = data;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<HabitProvider>(
      builder: (context, habitProvider, child) {
        final activeHabits = habitProvider.activeHabits;

        if (activeHabits.isEmpty) {
          return const SizedBox.shrink();
        }

        return Card(
          margin: const EdgeInsets.all(16),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Weekly Analytics',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 200,
                  child: _buildChart(activeHabits),
                ),
                const SizedBox(height: 16),
                ...activeHabits.map((habit) => _buildHabitStats(habit)),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildChart(List habits) {
    if (habits.isEmpty) {
      return const Center(child: Text('No data to display'));
    }

    // Get last 7 days
    final now = DateTime.now();
    final days = List.generate(7, (index) {
      return now.subtract(Duration(days: 6 - index));
    });

    return LineChart(
      LineChartData(
        gridData: FlGridData(show: true, drawVerticalLine: false),
        titlesData: FlTitlesData(
          leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                if (value.toInt() >= 0 && value.toInt() < days.length) {
                  return Text(
                    DateFormat('E').format(days[value.toInt()]),
                    style: const TextStyle(fontSize: 10),
                  );
                }
                return const Text('');
              },
            ),
          ),
        ),
        borderData: FlBorderData(show: true),
        lineBarsData: habits.take(3).map((habit) {
          final completions = _completionData[habit.id] ?? [];
          final spots = days.asMap().entries.map((entry) {
            final day = entry.value;
            final hasCompletion = completions.any((c) {
              final date = DateTime.parse(c['completedDate']);
              return date.year == day.year &&
                  date.month == day.month &&
                  date.day == day.day;
            });
            return FlSpot(entry.key.toDouble(), hasCompletion ? 1.0 : 0.0);
          }).toList();

          return LineChartBarData(
            spots: spots,
            isCurved: true,
            color: _getColorFromString(habit.color),
            barWidth: 3,
            dotData: FlDotData(show: true),
            belowBarData: BarAreaData(show: false),
          );
        }).toList(),
        minY: 0,
        maxY: 1.5,
      ),
    );
  }

  Widget _buildHabitStats(habit) {
    final completions = _completionData[habit.id] ?? [];
    final thisWeek = completions.length;
    final color = _getColorFromString(habit.color);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              habit.name,
              style: const TextStyle(fontSize: 14),
            ),
          ),
          Text(
            '$thisWeek/7 this week',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Color _getColorFromString(String colorString) {
    switch (colorString.toLowerCase()) {
      case 'green':
        return Colors.green;
      case 'blue':
        return Colors.blue;
      case 'purple':
        return Colors.purple;
      case 'orange':
        return Colors.orange;
      case 'red':
        return Colors.red;
      default:
        return Colors.green;
    }
  }
}

