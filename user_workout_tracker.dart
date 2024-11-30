import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // Import for date formatting
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class WorkoutTracker extends StatefulWidget {
  const WorkoutTracker({super.key});

  @override
  _WorkoutTrackerState createState() => _WorkoutTrackerState();
}

class _WorkoutTrackerState extends State<WorkoutTracker> {
  double _weight = 0;
  int _workouts = 0;
  List<Map<String, dynamic>> userRecords = [];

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
        userRecords.clear(); // Clear previous records

        for (var entry in progressData['data']) {
          DateTime workoutDate = DateTime.parse(entry['workout_date']);
          userRecords.add({
            'date': workoutDate,
            'weight': entry['weight'],
            'workouts': entry['workouts_per_day'],
          });
        }
        setState(() {});
      } else {
        print('Error fetching progress: ${progressData['message']}');
      }
    } else {
      print('Failed to fetch progress: ${response.statusCode}');
    }
  }

  Future<void> _submitProgress() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    int memberId = prefs.getInt('member_id') ?? 0;

    // Get the current date in the format yyyy-MM-dd
    String currentDate = DateFormat('yyyy-MM-dd').format(DateTime.now());

    // Prepare the data to be sent (Correct parameter name for workouts_per_day)
    Map<String, String> data = {
      'member_id': memberId.toString(),
      'weight': _weight.toString(),
      'workouts_per_day': _workouts.toString(),  // Fix parameter name here
      'workout_date': currentDate, // Add the current date here
    };

    // Print the data for debugging
    print('Submitting data: $data');

    final response = await http.post(
      Uri.parse('https://gymsync.helioho.st/script/update_progress.php'),
      body: data, // Send data in the form of a Map
    );

    if (response.statusCode == 200) {
      final responseBody = jsonDecode(response.body);

      // Check the success response from the API
      if (responseBody['success'] == true) {
        setState(() {
          _weight = 0;
          _workouts = 0;
        });
        await _fetchProgress(); // Reload progress after submission
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Progress submitted successfully!')),
        );
      } else {
        print('Error: ${responseBody['message']}');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to submit progress: ${responseBody['message']}')),
        );
      }
    } else {
      print('Failed to submit progress: ${response.statusCode}');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error submitting progress')),
      );
    }
  }

  Widget _buildRecordsList() {
    return SizedBox(
      height: 450, // Set a fixed height for the list
      child: ListView.builder(
        itemCount: userRecords.length,
        itemBuilder: (context, index) {
          final record = userRecords[index];
          return Card(
            margin: EdgeInsets.symmetric(vertical: 8),
            elevation: 3,
            child: ListTile(
              title: Text('${record['weight']} kg'),
              subtitle: Text('Workouts: ${record['workouts']} times\nDate: ${DateFormat.yMMMMd().format(record['date'])}'),
            ),
          );
        },
      ),
    );
  }

  Widget _buildInputFields() {
    return Column(
      children: [
        TextField(
          decoration: InputDecoration(
            labelText: 'Weight (kg)',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            filled: true,
            fillColor: Colors.white,
            contentPadding: EdgeInsets.all(16),
          ),
          keyboardType: TextInputType.number,
          onChanged: (value) {
            _weight = double.tryParse(value) ?? 0;
          },
        ),
        SizedBox(height: 16),
        TextField(
          decoration: InputDecoration(
            labelText: 'Number of Workouts per Day',  // Change label for clarity
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            filled: true,
            fillColor: Colors.white,
            contentPadding: EdgeInsets.all(16),
          ),
          keyboardType: TextInputType.number,
          onChanged: (value) {
            _workouts = int.tryParse(value) ?? 0;
          },
        ),
        SizedBox(height: 20),
        ElevatedButton(
          onPressed: _submitProgress,
          style: ElevatedButton.styleFrom(
            backgroundColor: Color(0xFF42A5F5), // Blue color for the button
            padding: EdgeInsets.symmetric(vertical: 16, horizontal: 40),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            elevation: 5,
          ),
          child: Text(
            'Submit Progress',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Color(0xFF42A5F5), // Blue color for header
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Progress Tracker',
            style: TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Track your progress here. Log your weight and the number of workouts per day.',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Tracker'),
        backgroundColor: Color(0xFF42A5F5), // Blue color for the AppBar
      ),
      body: SingleChildScrollView( // Wrap the body in a scrollable container
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _buildHeader(), // Header with label and description
            SizedBox(height: 20),
            _buildRecordsList(), // List displayed first
            SizedBox(height: 20),
            _buildInputFields(), // Input fields displayed at the bottom
          ],
        ),
      ),
    );
  }
}
