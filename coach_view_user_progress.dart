import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:intl/intl.dart'; // Import for date formatting

class WorkoutProgressPage extends StatefulWidget {
  final int memberId;

  const WorkoutProgressPage({super.key, required this.memberId});

  @override
  _WorkoutProgressPageState createState() => _WorkoutProgressPageState();
}

class _WorkoutProgressPageState extends State<WorkoutProgressPage> {
  List<FlSpot> weightData = [];
  List<FlSpot> workoutsData = [];
  List<Map<String, dynamic>> finishedWorkouts = [];

  @override
  void initState() {
    super.initState();
    _fetchProgress(); // Fetch progress on initialization
    _fetchFinishedWorkouts(); // Fetch finished workouts when the page loads
  }

  // Fetch progress data
  Future<void> _fetchProgress() async {
    final response = await http.get(
      Uri.parse(
        'https://gymsync.helioho.st/script/get_user_progress.php?member_id=${widget.memberId}',
      ),
    );

    if (response.statusCode == 200) {
      final progressData = jsonDecode(response.body);
      if (progressData['success'] == true) {
        weightData.clear();
        workoutsData.clear();

        for (var entry in progressData['data']) {
          DateTime workoutDate = DateTime.parse(entry['workout_date']);
          weightData.add(FlSpot(workoutDate.millisecondsSinceEpoch.toDouble(), entry['weight'].toDouble()));
          workoutsData.add(FlSpot(workoutDate.millisecondsSinceEpoch.toDouble(), entry['workouts_per_day'].toDouble())); // Now using workouts_per_day
        }
        setState(() {});
      } else {
        print('Error fetching progress: ${progressData['message']}');
      }
    } else {
      print('Failed to fetch progress: ${response.statusCode}');
    }
  }

  // Fetch finished workouts for the user
  Future<void> _fetchFinishedWorkouts() async {
    final response = await http.get(
      Uri.parse(
        'https://gymsync.helioho.st/script/get_user_finished_workouts.php?member_id=${widget.memberId}',
      ),
    );

    if (response.statusCode == 200) {
      final acceptedData = jsonDecode(response.body);
      bool success = acceptedData['success'] == true;

      if (success) {
        setState(() {
          finishedWorkouts = List<Map<String, dynamic>>.from(acceptedData['data'] ?? []);
        });
      } else {
        print('Error fetching finished workouts: ${acceptedData['message']}');
      }
    } else {
      print('Failed to fetch finished workouts: ${response.statusCode}');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Workout Progress')),
      body: SingleChildScrollView( // Enable scrolling
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Weight Diary', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              SizedBox(height: 10),
              _buildWeightLineChart(), // Weight line chart
              SizedBox(height: 20),
              Text('Workout Times Per Day', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              SizedBox(height: 10),
              _buildWorkoutBarChart(), // Workout bar chart for workouts per day
              SizedBox(height: 20),
              Text('Finished Workouts', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              SizedBox(height: 10),
              _buildFinishedWorkoutsList(), // List of finished workouts
            ],
          ),
        ),
      ),
    );
  }

  // Weight Line Chart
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

  // Workout Bar Chart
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
              maxY: 15,
            ),
          ),
        ),
      ),
    );
  }

  // Finished Workouts List with modern UI and icons
  Widget _buildFinishedWorkoutsList() {
    if (finishedWorkouts.isEmpty) {
      return Center(child: Text('No finished workouts available.'));
    }

    return SizedBox(
      height: 200,
      child: ListView.builder(
        itemCount: finishedWorkouts.length,
        itemBuilder: (context, index) {
          final workout = finishedWorkouts[index];
          return Card(
            margin: EdgeInsets.symmetric(vertical: 5),
            child: ListTile(
              leading: Icon(
                Icons.fitness_center,
                color: Colors.blue,
                size: 30,
              ),
              title: Text(workout['name'] ?? 'Unknown', style: TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Reps: ${workout['reps'] ?? 'N/A'}, Sets: ${workout['sets'] ?? 'N/A'}', style: TextStyle(color: Colors.grey[600])),
                  Text('Weight: ${workout['weight'] ?? 'N/A'}, Times Per Week: ${workout['timesPerWeek'] ?? 'N/A'}', style: TextStyle(color: Colors.grey[600])),
                  Text('Number of Workouts: ${workout['number_of_workouts'] ?? 'N/A'}', style: TextStyle(color: Colors.grey[600])),
                ],
              ),
              trailing: Icon(
                Icons.arrow_forward_ios,
                color: Colors.blue,
                size: 20,
              ),
              onTap: () {
                _showFinishedWorkoutDetails(workout);
              },
            ),
          );
        },
      ),
    );
  }

  // Function to display details for a selected finished workout
  void _showFinishedWorkoutDetails(Map<String, dynamic> workout) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Workout Details'),
          content: Text(
            'Workout Name: ${workout['name'] ?? 'N/A'}\n'
            'Reps: ${workout['reps'] ?? 'N/A'}\n'
            'Sets: ${workout['sets'] ?? 'N/A'}\n'
            'Weight: ${workout['weight'] ?? 'N/A'}\n'
            'Times Per Week: ${workout['timesPerWeek'] ?? 'N/A'}\n'
            'Number of Workouts: ${workout['number_of_workouts'] ?? 'N/A'}\n'
            'Notes: ${workout['notes'] ?? 'N/A'}',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text('Close'),
            ),
          ],
        );
      },
    );
  }
}
