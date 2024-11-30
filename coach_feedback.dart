import 'package:flutter/material.dart';
import 'dart:convert'; // For JSON decoding
import 'package:http/http.dart' as http; // For making HTTP requests
import 'package:shared_preferences/shared_preferences.dart'; // Import SharedPreferences
import 'coach_home.dart'; // Import the CoachHome screen
import 'member_selection.dart'; // Import the member selection screen

class CoachFeedback extends StatefulWidget {
  const CoachFeedback({super.key, required int coachId});

  @override
  _CoachFeedbackState createState() => _CoachFeedbackState();
}

class _CoachFeedbackState extends State<CoachFeedback> {
  final TextEditingController _feedbackController = TextEditingController();
  List<WorkoutTemplate> _workouts = [];
  int? _selectedMemberId;
  int? _selectedWorkoutId;
  String? _selectedMemberName;

  bool _isLoadingWorkouts = false;
  int? coachId; // We'll store coachId here

  @override
  void initState() {
    super.initState();
    _getCoachId(); // Fetch the coachId dynamically
  }

  // Fetch coachId from SharedPreferences dynamically
  Future<void> _getCoachId() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      coachId = prefs.getInt('coach_id'); // Get coachId from SharedPreferences
    });
    print("Coach ID fetched from SharedPreferences: $coachId"); // Debug log
  }

  // Fetch workouts for the selected member
  Future<void> _fetchWorkouts(int memberId) async {
    setState(() {
      _isLoadingWorkouts = true;
    });

    try {
      final response = await http.get(
        Uri.parse('https://gymsync.helioho.st/script/get_user_finished_workouts.php?member_id=$memberId'),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body); // Decode as a map
        print('Fetched workouts data: $data'); // Debugging log

        // Check if the response contains a list under the appropriate key
        if (data['data'] != null) {
          setState(() {
            _workouts = (data['data'] as List)
                .map((item) => WorkoutTemplate.fromJson(item))
                .toList();
            _isLoadingWorkouts = false;
          });
        } else {
          setState(() {
            _isLoadingWorkouts = false;
          });
          print('No workouts found in response.');
        }
      } else {
        print('Failed to load workouts: ${response.statusCode}');
        setState(() {
          _isLoadingWorkouts = false;
        });
      }
    } catch (e) {
      print('Error fetching workouts: $e');
      setState(() {
        _isLoadingWorkouts = false;
      });
    }
  }

  // Submit feedback for the selected member and workout template
  Future<void> _submitFeedback() async {
    if (_selectedMemberId == null || _selectedWorkoutId == null || _feedbackController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Please fill all fields.')));
      return;
    }

    try {
      final response = await http.post(
        Uri.parse('https://gymsync.helioho.st/script/submit_feedback.php'),
        headers: {"Content-Type": "application/json"},
        body: json.encode({
          'template_id': _selectedWorkoutId,
          'coach_id': coachId,
          'member_id': _selectedMemberId,
          'message': _feedbackController.text,
        }),
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        if (responseData['success']) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Feedback submitted successfully!')));
          Navigator.of(context).pop(); // Close the feedback form
        } else {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: ${responseData['error']}')));
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to submit feedback.')));
      }
    } catch (error) {
      print('Error submitting feedback: $error');
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('An error occurred while submitting feedback.')));
    }
  }

  // Navigate to member selection screen
  Future<void> _selectMember() async {
    final selectedMemberId = await Navigator.push<int>(
      context,
      MaterialPageRoute(
        builder: (context) => MemberSelectionScreen(coachId: coachId!),
      ),
    );

    if (selectedMemberId != null) {
      setState(() {
        _selectedMemberId = selectedMemberId;
        _selectedMemberName = 'Member ID: $selectedMemberId'; 
        _fetchWorkouts(selectedMemberId); // Fetch workouts for the selected member
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Coach Feedback'),
        backgroundColor: Colors.blueAccent, // Hex color code
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => CoachHome(), // Replace with CoachHome
              ),
            );
          },
        ),
      ),
      body: SingleChildScrollView( // Wrap the body with a scrollable view
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Select Member Section (same structure as in Add Template)
              ElevatedButton.icon(
                onPressed: _selectMember,
                icon: const Icon(Icons.person_add, size: 18),
                label: Text(_selectedMemberId == null ? 'Select Member' : 'Change Member'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueAccent,
                  padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 40.0),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  textStyle: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              if (_selectedMemberId != null) ...[
                const SizedBox(height: 8),
                Text('Selected Member: $_selectedMemberName', style: TextStyle(color: Colors.blue)),
              ],
              const SizedBox(height: 16),

              // Select Workout Template Section
              Text('Select a Workout Template:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              _isLoadingWorkouts
                  ? Center(child: CircularProgressIndicator())
                  : DropdownButton<int>( 
                      hint: Text('Select Workout Template'),
                      value: _selectedWorkoutId,
                      onChanged: (value) {
                        setState(() {
                          _selectedWorkoutId = value;
                        });
                      },
                      items: _workouts.map((workout) {
                        return DropdownMenuItem<int>(
                          value: workout.id,
                          child: Text(workout.name),
                        );
                      }).toList(),
                    ),
              SizedBox(height: 16),

              // Feedback Message Section
              TextField(
                controller: _feedbackController,
                decoration: InputDecoration(
                  border: OutlineInputBorder(),
                  labelText: 'Feedback Message',
                  hintText: 'Write your feedback here...',
                  contentPadding: EdgeInsets.all(16),
                ),
                maxLines: 5,
              ),
              SizedBox(height: 16),

              // Submit Button
              ElevatedButton(
                onPressed: _submitFeedback,
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 16.0, horizontal: 40.0),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  textStyle: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                child: Text('Submit Feedback'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Model classes for Member and WorkoutTemplate
class Member {
  final int id;
  final String name;

  Member({required this.id, required this.name});

  factory Member.fromJson(Map<String, dynamic> json) {
    return Member(
      id: json['member_id'],
      name: json['username'],
    );
  }
}

class WorkoutTemplate {
  final int id;
  final String name;

  WorkoutTemplate({required this.id, required this.name});

  factory WorkoutTemplate.fromJson(Map<String, dynamic> json) {
    return WorkoutTemplate(
      id: json['template_id'],
      name: json['name'],
    );
  }
}
