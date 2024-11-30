import 'package:flutter/material.dart';
import 'dart:convert'; // For JSON decoding
import 'package:http/http.dart' as http; // For making HTTP requests
import 'package:shared_preferences/shared_preferences.dart'; // For storing and retrieving member_id

class UserSuggestedWorkouts extends StatefulWidget {
  const UserSuggestedWorkouts({super.key});

  @override
  _UserSuggestedWorkoutsState createState() => _UserSuggestedWorkoutsState();
}

class _UserSuggestedWorkoutsState extends State<UserSuggestedWorkouts> {
  List<Workout> _suggestedWorkouts = []; // Stores the suggested workouts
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
    _fetchSuggestedWorkouts(); // Fetch workouts after member ID is retrieved
  }

  // Fetch suggested workouts for the logged-in user
  Future<void> _fetchSuggestedWorkouts() async {
    if (loggedInMemberId == null) return; // Ensure member ID is available

    try {
      final response = await http.get(
        Uri.parse('https://gymsync.helioho.st/script/get_user_workout.php?member_id=$loggedInMemberId'),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);

        setState(() {
          _suggestedWorkouts = data.map((item) => Workout.fromJson(item)).toList();

          // Sort the workouts in descending order by id (newest workouts first)
          _suggestedWorkouts.sort((a, b) => b.id.compareTo(a.id));
        });
      } else {
        print('Failed to load workouts: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching workouts: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Suggested Workouts'),
        backgroundColor: Color(0xFF42A5F5),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: _suggestedWorkouts.isNotEmpty
            ? ListView.builder(
                itemCount: _suggestedWorkouts.length,
                itemBuilder: (context, index) {
                  return GestureDetector(
                    onTap: () => _showWorkoutDetails(_suggestedWorkouts[index]),
                    child: _buildWorkoutContainer(_suggestedWorkouts[index]),
                  );
                },
              )
            : Center(child: Text('No suggested workouts available.')),
      ),
    );
  }

  // Build a modern card for each workout
  Widget _buildWorkoutContainer(Workout workout) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10.0),
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.0),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            spreadRadius: 2,
            blurRadius: 5,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title and template name with icon
          Row(
            children: [
              Icon(Icons.fitness_center, color: Colors.blue[600], size: 22),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  workout.name,
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Workout details
          Text('Reps: ${workout.reps}', style: TextStyle(fontSize: 14, color: Colors.grey[600])),
          const SizedBox(height: 5),
          Text('Sets: ${workout.sets}', style: TextStyle(fontSize: 14, color: Colors.grey[600])),
          const SizedBox(height: 5),
          Text('Times Per Week: ${workout.timesPerWeek}', style: TextStyle(fontSize: 14, color: Colors.grey[600])),
          const SizedBox(height: 5),
          Text('Notes: ${workout.notes}', style: TextStyle(fontSize: 14, color: Colors.grey[600])),
          const SizedBox(height: 10),

          // Show status and action buttons
          Text(
            'Status: ${workout.status}',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: _getStatusColor(workout.status)),
          ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }

  // Show detailed workout in a dialog with accept/reject buttons inside the dialog
  void _showWorkoutDetails(Workout workout) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(workout.name),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Reps: ${workout.reps}'),
              Text('Sets: ${workout.sets}'),
              Text('Times Per Week: ${workout.timesPerWeek}'),
              Text('Notes: ${workout.notes}'),
              Text('Status: ${workout.status}'),
            ],
          ),
          actions: [
            if (workout.status == 'pending') ...[
              ElevatedButton(
                onPressed: () => _acceptWorkout(workout),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                child: Text('Accept'),
              ),
              ElevatedButton(
                onPressed: () => _rejectWorkout(workout),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                child: Text('Reject'),
              ),
            ],
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('Close'),
            ),
          ],
        );
      },
    );
  }

  // Function to accept workout
  void _acceptWorkout(Workout workout) async {
    final response = await http.post(
      Uri.parse('https://gymsync.helioho.st/script/accept_reject_workout.php'),
      headers: {"Content-Type": "application/json"},
      body: json.encode({'template_id': workout.id, 'action': 'accept'}),
    );

    if (response.statusCode == 200) {
      final responseData = json.decode(response.body);
      if (responseData['success']) {
        setState(() {
          workout.status = 'accepted'; // Update status in local state
        });
        print('Accepted workout: ${workout.name}');
      } else {
        print('Error: ${responseData['error']}');
      }
    } else {
      print('Failed to accept workout: ${response.statusCode}');
    }
  }

  // Function to reject workout
  void _rejectWorkout(Workout workout) async {
    final response = await http.post(
      Uri.parse('https://gymsync.helioho.st/script/accept_reject_workout.php'),
      headers: {"Content-Type": "application/json"},
      body: json.encode({'template_id': workout.id, 'action': 'reject'}),
    );

    if (response.statusCode == 200) {
      final responseData = json.decode(response.body);
      if (responseData['success']) {
        setState(() {
          workout.status = 'rejected'; // Update status in local state
        });
        print('Rejected workout: ${workout.name}');
      } else {
        print('Error: ${responseData['error']}');
      }
    } else {
      print('Failed to reject workout: ${response.statusCode}');
    }
  }

  // Get color based on workout status
  Color _getStatusColor(String status) {
    if (status == 'accepted') {
      return Colors.green;
    } else if (status == 'rejected') {
      return Colors.red;
    } else {
      return Colors.orange; // Pending
    }
  }
}

class Workout {
  final int id;
  final String name;
  final int reps;
  final int sets;
  final int timesPerWeek;
  final String notes;
  final int coachId;
  String status;

  Workout({
    required this.id,
    required this.name,
    required this.reps,
    required this.sets,
    required this.timesPerWeek,
    required this.notes,
    required this.coachId,
    this.status = 'pending', // Default status is pending
  });

  factory Workout.fromJson(Map<String, dynamic> json) {
    return Workout(
      id: json['template_id'],
      name: json['name'],
      reps: json['reps'],
      sets: json['sets'],
      timesPerWeek: json['timesPerWeek'],
      notes: json['notes'],
      coachId: json['coach_id'],
      status: json['status'] ?? 'pending',
    );
  }
}
