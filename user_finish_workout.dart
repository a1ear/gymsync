import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class UserFinishWorkout extends StatefulWidget {
  final int memberId;  // Only memberId is required

  const UserFinishWorkout({super.key, required this.memberId});

  @override
  _UserFinishWorkoutState createState() => _UserFinishWorkoutState();
}

class _UserFinishWorkoutState extends State<UserFinishWorkout> {
  List<dynamic> _acceptedWorkouts = []; // List to store accepted workouts
  bool _isLoading = false;
  String _statusMessage = '';

  // TextEditingController for user input
  TextEditingController _weightController = TextEditingController();
  TextEditingController _numberOfWorkoutsController = TextEditingController(); // Updated variable name

  @override
  void initState() {
    super.initState();
    _fetchAcceptedWorkouts();
  }

  // Fetch the list of accepted workouts based on the member_id
  Future<void> _fetchAcceptedWorkouts() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final response = await http.get(
        Uri.parse('https://gymsync.helioho.st/script/get_user_accepted_workouts.php?member_id=${widget.memberId}'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        // Check if the response contains the workouts
        if (data['success'] == true && data['data'] != null) {
          setState(() {
            _acceptedWorkouts = data['data'];
          });
        } else {
          setState(() {
            _statusMessage = data['message'] ?? 'No accepted workouts found.';
          });
        }
      } else {
        setState(() {
          _statusMessage = 'Error fetching workouts.';
        });
      }
    } catch (e) {
      setState(() {
        _statusMessage = 'Error fetching workouts: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  // Function to handle the finish workout request
  Future<void> _finishWorkout(int workoutId) async {
    // Show confirmation dialog before finishing the workout
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Confirm Finish Workout'),
          content: const Text('This workout will be finished and the coach will be notified. Do you want to proceed?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Close the dialog
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.of(context).pop(); // Close the dialog
                _updateWorkoutStatus(workoutId); // Proceed with updating the workout status
              },
              child: const Text('Finish'),
            ),
          ],
        );
      },
    );
  }

  // Function to update the workout status to finished based on member_id
  Future<void> _updateWorkoutStatus(int workoutId) async {
    setState(() {
      _isLoading = true;
    });

    try {
      final response = await http.post(
        Uri.parse('https://gymsync.helioho.st/script/finish_workout.php'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'workout_id': workoutId,
          'member_id': widget.memberId,  // Only send member_id
          'weight': _weightController.text.trim(), // Send the entered weight
          'number_of_workouts': _numberOfWorkoutsController.text.trim(), // Send the entered number of workouts per week
        }),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success']) {
          setState(() {
            _statusMessage = 'Workout finished and coach notified.';
            _isLoading = false;
            _weightController.clear();
            _numberOfWorkoutsController.clear();
          });
        } else {
          setState(() {
            _statusMessage = 'Error finishing workout: ${data['message']}';
            _isLoading = false;
          });
        }
      } else {
        setState(() {
          _statusMessage = 'Error finishing workout. Please try again.';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _statusMessage = 'Error finishing workout: $e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Finish Workout'),
        backgroundColor: Colors.blueAccent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _acceptedWorkouts.isEmpty
                    ? Center(child: Text('No accepted workouts available.'))
                    : Expanded(
                        child: ListView.builder(
                          itemCount: _acceptedWorkouts.length,
                          itemBuilder: (context, index) {
                            final workout = _acceptedWorkouts[index];
                            return Card(
                              child: ListTile(
                                title: Text(workout['name']),
                                subtitle: Text('Status: ${workout['status']}'),
                                onTap: () {
                                  // Show dialog to confirm finishing the workout
                                  _showFinishWorkoutDialog(workout['template_id']);
                                },
                              ),
                            );
                          },
                        ),
                      ),
            const SizedBox(height: 20),
            Text(_statusMessage),
          ],
        ),
      ),
    );
  }

  // Show the input dialog for weight and number of workouts
  void _showFinishWorkoutDialog(int workoutId) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Finish Workout'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _weightController,
                decoration: const InputDecoration(labelText: 'Enter your weight (kg)'),
                keyboardType: TextInputType.number,
              ),
              TextField(
                controller: _numberOfWorkoutsController,
                decoration: const InputDecoration(labelText: 'Enter number of workouts per week'),
                keyboardType: TextInputType.number,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Close the dialog
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.of(context).pop(); // Close the dialog
                _finishWorkout(workoutId); // Proceed with the finish workout
              },
              child: const Text('Finish'),
            ),
          ],
        );
      },
    );
  }
}
