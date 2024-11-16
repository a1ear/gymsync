import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class UserHistory extends StatefulWidget {
  @override
  _UserHistoryState createState() => _UserHistoryState();
}

class _UserHistoryState extends State<UserHistory> {
  List<Workout> _acceptedWorkouts = []; // Stores the accepted workouts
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
    _fetchAcceptedWorkouts(); // Fetch workouts after member ID is retrieved
  }

  // Fetch accepted workouts for the logged-in user
  Future<void> _fetchAcceptedWorkouts() async {
    if (loggedInMemberId == null) return; // Ensure member ID is available

    try {
      final response = await http.get(
        Uri.parse('https://gymsync.helioho.st/script/get_user_accepted_workouts.php?member_id=$loggedInMemberId'),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body)['data'];
        setState(() {
          _acceptedWorkouts = data.map((item) => Workout.fromJson(item)).toList();
        });
      } else {
        print('Failed to load accepted workouts: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching accepted workouts: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Accepted Workouts'),
        backgroundColor: Color(0xFF42A5F5), // App bar color
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: _acceptedWorkouts.isNotEmpty
            ? ListView.builder(
                itemCount: _acceptedWorkouts.length,
                itemBuilder: (context, index) {
                  return _buildWorkoutContainer(_acceptedWorkouts[index]);
                },
              )
            : Center(child: Text('No accepted workouts available.')),
      ),
    );
  }

  // Build workout container for each workout with modern UI enhancements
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
              Text('Times Per Week: ${workout.timesPerWeek}', style: TextStyle(fontSize: 16, color: Colors.grey[700])),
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
  final int timesPerWeek;
  final String notes;

  Workout({
    required this.id,
    required this.name,
    required this.reps,
    required this.sets,
    required this.timesPerWeek,
    required this.notes,
  });

  factory Workout.fromJson(Map<String, dynamic> json) {
    return Workout(
      id: json['template_id'],
      name: json['name'],
      reps: json['reps'],
      sets: json['sets'],
      timesPerWeek: json['timesPerWeek'],
      notes: json['notes'],
    );
  }
}
