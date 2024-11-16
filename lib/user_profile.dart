import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fl_chart/fl_chart.dart'; // Import fl_chart for the graphs
import 'package:intl/intl.dart'; // Import for date formatting
import 'package:http/http.dart' as http; // For making HTTP requests

class UserProfile extends StatefulWidget {
  @override
  _UserProfileState createState() => _UserProfileState();
}

class _UserProfileState extends State<UserProfile> {
  String _username = '';
  String _birthday = '';
  String _sex = '';
  String _goal = '';
  double _initialWeight = 0; // Initial weight
  double _currentWeight = 0; // Current weight from progress
  bool _isLoading = true; // Track loading state

  List<FlSpot> weightData = [];  // Data for the weight graph
  List<FlSpot> workoutsData = []; // Data for the workouts graph

  @override
  void initState() {
    super.initState();
    _loadUserData(); // Load user profile data
  }

  // Load user data with error handling
  Future<void> _loadUserData() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      setState(() {
        _username = prefs.getString('username') ?? '';
        _birthday = prefs.getString('birthday') ?? '';
        _sex = prefs.getString('sex') ?? '';
        _goal = prefs.getString('goal') ?? '';
        _initialWeight = double.tryParse(prefs.getString('weight') ?? '0') ?? 0;
        _currentWeight = _initialWeight; // Initialize current weight to initial weight
      });

      // Fetch the user's progress data
      await _fetchUserProgress();

      setState(() {
        _isLoading = false; // Set loading to false when done
      });
    } catch (e) {
      print("Error loading user data: $e");
      setState(() {
        _isLoading = false; // Ensure loading is false even on error
      });
    }
  }

  // Fetch user's progress (weight and workouts data)
  Future<void> _fetchUserProgress() async {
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

        // Iterate over the data and populate the graphs
        for (var entry in progressData['data']) {
          DateTime workoutDate = DateTime.parse(entry['workout_date']);
          weightData.add(FlSpot(workoutDate.millisecondsSinceEpoch.toDouble(), entry['weight']));
          workoutsData.add(FlSpot(workoutDate.millisecondsSinceEpoch.toDouble(), entry['workouts_per_day'].toDouble()));

          setState(() {}); // Refresh the UI after adding data
        }
      } else {
        print('Error fetching progress: ${progressData['message']}');
      }
    } else {
      print('Failed to fetch progress: ${response.statusCode}');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('User Profile'),
        backgroundColor: Color(0xFF42A5F5), // Blue color for the AppBar
      ),
      body: Center(
        child: _isLoading
            ? Center(child: CircularProgressIndicator()) // Show loading indicator if data is still loading
            : SingleChildScrollView( // Use ScrollView to prevent overflow
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      // Profile Avatar
                      CircleAvatar(
                        radius: 80,
                        backgroundColor: Colors.white,
                        child: Icon(
                          Icons.person,
                          size: 80,
                          color: Colors.blue[900],
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Profile Data Card
                      Card(
                        elevation: 5,
                        shadowColor: Colors.black.withOpacity(0.1),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildProfileDetail('Username', _username),
                              _buildProfileDetail('Birthday', _birthday),
                              _buildProfileDetail('Sex', _sex),
                              _buildProfileDetail('Goal', _goal),
                              _buildProfileDetail('Initial Weight', '$_initialWeight kg'),
                              _buildProfileDetail('Current Weight', '$_currentWeight kg'),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 30),

                      // Weight Line Chart (Refined)
                      _buildWeightLineChart(),

                      const SizedBox(height: 30),

                      // Workout Bar Chart (Scrollable)
                      _buildWorkoutBarChart(),
                    ],
                  ),
                ),
              ),
      ),
    );
  }

  // Reusable widget to display profile details
  Widget _buildProfileDetail(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: Colors.blueGrey),
          ),
          Text(
            value,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w400),
          ),
        ],
      ),
    );
  }

  // Weight Line Chart (Refined with smooth lines)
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


  // Workout Bar Chart (Scrollable with better spacing)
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
}
