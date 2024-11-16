import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:intl/intl.dart'; // Import for date formatting

class WorkoutProgressPage extends StatefulWidget {
  final int memberId;

  const WorkoutProgressPage({Key? key, required this.memberId}) : super(key: key);

  @override
  _WorkoutProgressPageState createState() => _WorkoutProgressPageState();
}

class _WorkoutProgressPageState extends State<WorkoutProgressPage> {
  List<FlSpot> weightData = [];
  List<FlSpot> workoutsData = []; // This will now represent workouts per day
  List<Map<String, dynamic>> acceptedWorkouts = [];
  
  String selectedDate = '';
  int selectedWorkouts = 0;

  @override
  void initState() {
    super.initState();
    _fetchProgress(); // Fetch progress on initialization
    _fetchAcceptedWorkouts(); // Fetch accepted workouts when the page loads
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

  // Fetch only accepted workouts for the user
  Future<void> _fetchAcceptedWorkouts() async {
    final response = await http.get(
      Uri.parse(
        'https://gymsync.helioho.st/script/get_user_accepted_workouts.php?member_id=${widget.memberId}',
      ),
    );

    if (response.statusCode == 200) {
      final acceptedData = jsonDecode(response.body);
      bool success = acceptedData['success'] == true;

      if (success) {
        setState(() {
          acceptedWorkouts = List<Map<String, dynamic>>.from(acceptedData['data'] ?? []);
        });
      } else {
        print('Error fetching accepted workouts: ${acceptedData['message']}');
      }
    } else {
      print('Failed to fetch accepted workouts: ${response.statusCode}');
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
              Text('Accepted Workouts', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              SizedBox(height: 10),
              _buildAcceptedWorkoutsList(), // List of accepted workouts
            ],
          ),
        ),
      ),
    );
  }

  // Weight line chart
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
        ),
      ),
    );
  }
 Widget _buildWorkoutBarChart() {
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
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal, // Allow horizontal scrolling
        child: Container(
          width: workoutsData.length * 20.0,  // Adjust based on number of records
          child: BarChart(
            BarChartData(
              barTouchData: BarTouchData(
                touchTooltipData: BarTouchTooltipData(
                  getTooltipItem: (group, groupIndex, rod, rodIndex) {
                    DateTime date = DateTime.fromMillisecondsSinceEpoch(group.x.toInt());
                    return BarTooltipItem(
                      '${DateFormat.yMMMMd().format(date)}\nWorkouts: ${rod.toY}',
                      TextStyle(color: Colors.white),
                    );
                  },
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
                      width: 12, // Reduce bar width to give more space between bars
                    ),
                  ],
                );
              }).toList(),
              titlesData: FlTitlesData(show: false),
              borderData: FlBorderData(show: false),
              gridData: FlGridData(show: true),
            ),
          ),
        ),
      ),
    );
  }


  // Accepted workouts list
  Widget _buildAcceptedWorkoutsList() {
    if (acceptedWorkouts.isEmpty) {
      return Center(child: Text('No accepted workouts available.'));
    }

    return Container(
      height: 200, // Fixed height for the list
      child: ListView.builder(
        itemCount: acceptedWorkouts.length,
        itemBuilder: (context, index) {
          final workout = acceptedWorkouts[index];
          return Card(
            margin: EdgeInsets.symmetric(vertical: 5),
            child: ListTile(
              title: Text(workout['name'] ?? 'Unknown'),
              subtitle: Text('Reps: ${workout['reps'] ?? 'N/A'}, Sets: ${workout['sets'] ?? 'N/A'}, Notes: ${workout['notes'] ?? 'N/A'}'),
              onTap: () {
                _showAcceptedWorkoutDetails(workout); // Show details of the accepted workout
              },
            ),
          );
        },
      ),
    );
  }

  // Function to display details for a selected accepted workout
  void _showAcceptedWorkoutDetails(Map<String, dynamic> workout) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Workout Details'),
          content: Text(
            'Workout Name: ${workout['workout_name'] ?? 'N/A'}\n'
            'Reps: ${workout['reps'] ?? 'N/A'}\n'
            'Sets: ${workout['sets'] ?? 'N/A'}\n'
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
