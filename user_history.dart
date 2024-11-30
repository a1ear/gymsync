import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class UserHistory extends StatefulWidget {
  const UserHistory({super.key});

  @override
  _UserHistoryState createState() => _UserHistoryState();
}

class _UserHistoryState extends State<UserHistory> {
  List<Workout> _finishedWorkouts = []; // Stores the finished workouts
  int? loggedInMemberId; // To hold the logged-in member ID

  @override
  void initState() {
    super.initState();
    _fetchMemberId(); // Fetch the logged-in member ID
  }

  // Fetch the logged-in member ID from SharedPreferences
  Future<void> _fetchMemberId() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      loggedInMemberId = prefs.getInt('member_id'); // Get the logged-in member ID
    });
    _fetchFinishedWorkouts(); // Fetch finished workouts after member ID is retrieved
  }

  // Fetch finished workouts for the logged-in user
  Future<void> _fetchFinishedWorkouts() async {
    if (loggedInMemberId == null) return; // Ensure member ID is available

    try {
      final response = await http.get(
        Uri.parse('https://gymsync.helioho.st/script/get_user_finished_workouts.php?member_id=$loggedInMemberId'),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        if (data['success'] == true && data['data'] != null) {
          final List<dynamic> workoutsData = data['data'] ?? [];
          setState(() {
            _finishedWorkouts = workoutsData.map((item) => Workout.fromJson(item)).toList();
          });
        } else {
          print('No finished workouts found or error in the response: ${data['message']}');
        }
      } else {
        print('Failed to load finished workouts: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching finished workouts: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Finished Workouts'),
        backgroundColor: Color(0xFF42A5F5), // App bar color
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: _finishedWorkouts.isNotEmpty
            ? ListView.builder(
                itemCount: _finishedWorkouts.length,
                itemBuilder: (context, index) {
                  return _buildWorkoutContainer(_finishedWorkouts[index]);
                },
              )
            : Center(child: Text('No finished workouts available.')),
      ),
    );
  }

  // Build workout container for each finished workout with additional data
  Widget _buildWorkoutContainer(Workout workout) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 12.0),
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15.0),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.3),
            spreadRadius: 2,
            blurRadius: 8,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Workout Name
          Text(workout.name, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.blue[800])),
          const SizedBox(height: 8),
          
          // Reps Row
          Row(
            children: [
              Icon(Icons.repeat, color: Colors.blue[600], size: 20),
              const SizedBox(width: 10),
              Text('Reps: ${workout.reps}', style: TextStyle(fontSize: 16, color: Colors.grey[700])),
            ],
          ),
          const SizedBox(height: 6),
          
          // Sets Row
          Row(
            children: [
              Icon(Icons.add_circle_outline, color: Colors.blue[600], size: 20),
              const SizedBox(width: 10),
              Text('Sets: ${workout.sets}', style: TextStyle(fontSize: 16, color: Colors.grey[700])),
            ],
          ),
          const SizedBox(height: 6),

          // Times Per Week Row
          Row(
            children: [
              Icon(Icons.schedule, color: Colors.blue[600], size: 20),
              const SizedBox(width: 10),
              Text('Number of Workouts: ${workout.timesPerWeek}', style: TextStyle(fontSize: 16, color: Colors.grey[700])),
            ],
          ),
          const SizedBox(height: 6),

          // Weight Row
          Row(
            children: [
              Icon(Icons.fitness_center, color: Colors.blue[600], size: 20),
              const SizedBox(width: 10),
              Text('Weight: ${workout.weight} kg', style: TextStyle(fontSize: 16, color: Colors.grey[700])),
            ],
          ),
          const SizedBox(height: 6),

          // Notes Row
          Row(
            children: [
              Icon(Icons.note_alt, color: Colors.blue[600], size: 20),
              const SizedBox(width: 10),
              Expanded(child: Text('Notes: ${workout.notes}', style: TextStyle(fontSize: 16, color: Colors.grey[700]))),
            ],
          ),
        ],
      ),
    );
  }
}

// Workout model class to map JSON response to Dart object
class Workout {
  final int id;
  final String name;
  final int reps;
  final int sets;
  final int timesPerWeek;  // Now treated as integer
  final double weight;  // Added weight field
  final String notes;

  Workout({
    required this.id,
    required this.name,
    required this.reps,
    required this.sets,
    required this.timesPerWeek,
    required this.weight,
    required this.notes,
  });

  factory Workout.fromJson(Map<String, dynamic> json) {
    return Workout(
      id: json['template_id'],
      name: json['name'],
      reps: json['reps'],
      sets: json['sets'],
      timesPerWeek: json['timesPerWeek'],
      weight: json['weight'] != null ? json['weight'].toDouble() : 0.0, // Default to 0.0 if null
      notes: json['notes'],
    );
  }
}
