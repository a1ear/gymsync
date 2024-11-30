import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart'; // Import for date formatting
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'user_workout_tracker.dart'; // Import WorkoutTracker screen

class WorkoutProgress extends StatefulWidget {
  const WorkoutProgress({super.key});

  @override
  _WorkoutProgressState createState() => _WorkoutProgressState();
}

class _WorkoutProgressState extends State<WorkoutProgress> {
  List<FlSpot> weightData = [];
  List<FlSpot> workoutsData = [];

  @override
  void initState() {
    super.initState();
    _fetchProgress(); // Fetch existing progress on initialization
  }

  Future<void> _fetchProgress() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    int memberId = prefs.getInt('member_id') ?? 0;

    final response = await http.get(
      Uri.parse('https://gymsync.helioho.st/script/get_user_progress.php?member_id=$memberId'),
    );

    if (response.statusCode == 200) {
      final progressData = jsonDecode(response.body);
      if (progressData['success'] == true) {
        weightData.clear();
        workoutsData.clear();

        for (var entry in progressData['data']) {
          DateTime workoutDate = DateTime.parse(entry['workout_date']);

          // Ensure values are cast to double
          double weight = (entry['weight'] as num).toDouble();
          double workoutsPerDay = (entry['workouts_per_day'] as num).toDouble();

          weightData.add(FlSpot(workoutDate.millisecondsSinceEpoch.toDouble(), weight));
          workoutsData.add(FlSpot(workoutDate.millisecondsSinceEpoch.toDouble(), workoutsPerDay));
        }

        setState(() {});
      } else {
        print('Error fetching progress: ${progressData['message']}');
      }
    } else {
      print('Failed to fetch progress: ${response.statusCode}');
    }
  }

  Widget _buildWeightLineChart() {
    return Container(
      height: 220,
      padding: EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.3),
            spreadRadius: 2,
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: LineChart(
        LineChartData(
          lineBarsData: [
            LineChartBarData(
              spots: weightData,
              isCurved: true,
              color: Colors.green,
              barWidth: 4,
              belowBarData: BarAreaData(show: true, color: Colors.green.withOpacity(0.3)),
            ),
          ],
          titlesData: FlTitlesData(show: false),
          borderData: FlBorderData(show: false),
          lineTouchData: LineTouchData(
            touchTooltipData: LineTouchTooltipData(
              getTooltipItems: (touchedSpots) {
                return touchedSpots.map((spot) {
                  DateTime date = DateTime.fromMillisecondsSinceEpoch(spot.x.toInt());
                  return LineTooltipItem(
                    '${DateFormat.yMMMMd().format(date)}\nWeight: ${spot.y}',
                    TextStyle(color: Colors.white),
                  );
                }).toList();
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildWorkoutBarChart() {
    return Container(
      height: 300,
      padding: EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.3),
            spreadRadius: 2,
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SizedBox(
          width: workoutsData.length * 20.0,
          child: BarChart(
            BarChartData(
              barTouchData: BarTouchData(
                touchTooltipData: BarTouchTooltipData(
                  getTooltipItem: (group, groupIndex, rod, rodIndex) {
                    DateTime date = DateTime.fromMillisecondsSinceEpoch(group.x.toInt());
                    return BarTooltipItem(
                      '${DateFormat.yMMMMd().format(date)}\nWorkouts: ${rod.toY}',
                      TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    );
                  },
                  tooltipPadding: const EdgeInsets.all(10),
                  tooltipMargin: 5,
                ),
              ),
              barGroups: workoutsData.map((FlSpot spot) {
                return BarChartGroupData(
                  x: spot.x.toInt(),
                  barRods: [
                    BarChartRodData(
                      toY: spot.y,
                      gradient: LinearGradient(
                        colors: [
                          Colors.blue.withOpacity(0.5),
                          Colors.blue,
                        ],
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                      ),
                      width: 12,
                    ),
                  ],
                );
              }).toList(),
              titlesData: FlTitlesData(show: false),
              borderData: FlBorderData(show: false),
              gridData: FlGridData(show: true),
              maxY: 15.0,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Workout Progress'),
        backgroundColor: Color(0xFF42A5F5),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Color(0xFF42A5F5),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Track Your Progress',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'View your workout progress and track your weight and daily workouts.',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 20),
              Text(
                'Weight Diary',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 10),
              _buildWeightLineChart(),
              SizedBox(height: 20),
              Text(
                'Workout Times Per Day',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 10),
              _buildWorkoutBarChart(),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => WorkoutTracker()),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFF42A5F5),
                  padding: EdgeInsets.symmetric(vertical: 16, horizontal: 40),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  elevation: 5,
                ),
                child: Text(
                  'Go to Workout Tracker',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
