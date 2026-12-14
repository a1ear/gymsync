import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:gymsync/coach_home.dart';
import 'package:gymsync/coach_add_template.dart';

class CoachTemplate extends StatefulWidget {
  const CoachTemplate({super.key});

  @override
  _CoachTemplateState createState() => _CoachTemplateState();
}

class _CoachTemplateState extends State<CoachTemplate> {
  List<WorkoutTemplate> _createdTemplates = [];
  List<Map<String, dynamic>> assignedUsers = [];
  int? loggedInCoachId;
  bool _isLoading = true;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _fetchCoachId();
    _fetchAssignedUsers();
  }

  Future<void> _fetchCoachId() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      loggedInCoachId = prefs.getInt('coach_id');
    });
    _fetchTemplates();
    _fetchAssignedUsers();
  }

  Future<void> _fetchAssignedUsers() async {
    if (loggedInCoachId == null) return;

    try {
      final response = await http.get(
        Uri.parse('https://gymsync.helioho.st/script/get_assigned_users.php?coach_id=$loggedInCoachId'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          setState(() {
            assignedUsers = List<Map<String, dynamic>>.from(data['data'] ?? []);
            _isLoading = false;
          });
        } else {
          setState(() {
            _errorMessage = data['message'] ?? 'Error loading users.';
            _isLoading = false;
          });
        }
      } else {
        setState(() {
          _errorMessage = 'Failed to load users. Please try again.';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Error fetching assigned users: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _fetchTemplates() async {
    if (loggedInCoachId == null) return;

    try {
      final response = await http.get(
        Uri.parse('https://gymsync.helioho.st/script/workout_template_list.php?coach_id=$loggedInCoachId'),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        setState(() {
          _createdTemplates = data.map((item) => WorkoutTemplate.fromJson(item)).toList();
          _isLoading = false;
        });

        // Sort the templates in descending order by 'id' (newest first)
        _createdTemplates.sort((a, b) => b.id.compareTo(a.id));
      } else {
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Workout Template'),
        backgroundColor: Colors.blueAccent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => CoachHome(),
              ),
            );
          },
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Assigned Users", style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: Colors.blue)),
            const SizedBox(height: 10),
            _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _errorMessage.isNotEmpty
                    ? Center(child: Text(_errorMessage, style: TextStyle(color: Colors.red)))
                    : assignedUsers.isNotEmpty
                        ? Expanded(
                            flex: 1,
                            child: ListView.builder(
                              itemCount: assignedUsers.length,
                              itemBuilder: (context, index) {
                                return _buildUserCard(assignedUsers[index]);
                              },
                            ),
                          )
                        : Center(child: Text("No users assigned.")),
            const SizedBox(height: 20),
            Text("Created Templates", style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: Colors.blue)),
            const SizedBox(height: 10),
            _isLoading
                ? const Center(child: CircularProgressIndicator())
                : Expanded(
                    flex: 2,
                    child: SingleChildScrollView(
                      child: Column(
                        children: _createdTemplates.isNotEmpty
                            ? _createdTemplates.map((template) {
                                return _buildTemplateContainer(context, template);
                              }).toList()
                            : [Center(child: Text("No created templates available."))],
                      ),
                    ),
                  ),
          ],
        ),
      ),
      floatingActionButton: Align(
        alignment: Alignment.bottomRight,
        child: Padding(
          padding: const EdgeInsets.only(bottom: 16.0),
          child: FloatingActionButton(
            onPressed: _navigateToAddTemplate,
            backgroundColor: Colors.blue,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30.0)),
            child: const Icon(Icons.add, size: 30),
          ),
        ),
      ),
    );
  }

  Widget _buildUserCard(Map<String, dynamic> user) {
    return GestureDetector(
      onTap: () {
        _showUserProfileDialog(user);
      },
      child: Card(
        margin: const EdgeInsets.symmetric(vertical: 8.0),
        elevation: 4.0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15.0)),
        child: Container(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              Icon(Icons.account_circle, size: 60, color: Color(0xFF42A5F5)),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(user['username'] ?? 'Unknown', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 5),
                    Text('Goal: ${user['goal'] ?? 'N/A'}', style: TextStyle(fontSize: 14, color: Colors.grey[600])),
                    Text('Height: ${user['height']} cm', style: TextStyle(fontSize: 14, color: Colors.grey[600])),
                    Text('Weight: ${user['weight']} kg', style: TextStyle(fontSize: 14, color: Colors.grey[600])),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_ios, color: Colors.blue),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTemplateContainer(BuildContext context, WorkoutTemplate template) {
    return GestureDetector(
      onTap: () {
        _viewTemplateDetails(template);
      },
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8.0),
        padding: const EdgeInsets.all(16.0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15.0),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.2),
              spreadRadius: 2,
              blurRadius: 5,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            Icon(Icons.fitness_center, size: 40, color: Colors.blue),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(template.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500)),
                  const SizedBox(height: 5),
                  Text("Status: ${template.status}", style: TextStyle(fontSize: 14, color: Colors.grey[600])),
                  if (template.memberId != null)
                    Text("Member ID: ${template.memberId}", style: TextStyle(fontSize: 14, color: Colors.grey[600])),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios, color: Colors.blue),
          ],
        ),
      ),
    );
  }

  void _viewTemplateDetails(WorkoutTemplate template) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(template.name),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text("Reps: ${template.reps}"),
              Text("Sets: ${template.sets}"),
              Text("Times per Week: ${template.timesPerWeek}"),
              Text("Notes: ${template.notes}"),
              Text("Status: ${template.status}"),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

 void _showUserProfileDialog(Map<String, dynamic> user) {
  showDialog(
    context: context,
    builder: (context) {
      return AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15.0),
        ),
        title: Text(user['username'] ?? 'Unknown Profile'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Username: ${user['username'] ?? 'N/A'}', style: TextStyle(fontSize: 18)),
            Text('Member ID: ${user['member_id'] ?? 'N/A'}', style: TextStyle(fontSize: 18)),
            Text('Sex: ${user['sex'] ?? 'N/A'}', style: TextStyle(fontSize: 18)),
            Text('Height: ${user['height'] ?? 'N/A'} cm', style: TextStyle(fontSize: 18)),
            Text('Weight: ${user['weight'] ?? 'N/A'} kg', style: TextStyle(fontSize: 18)),
            // Add more fields as required
            // You can also display additional fields like 'goal', 'profile_picture' etc.
            if (user.containsKey('goal'))
              Text('Goal: ${user['goal'] ?? 'N/A'}', style: TextStyle(fontSize: 18)),
            if (user.containsKey('profile_picture'))
              Column(
                children: [
                  SizedBox(height: 10),
                  Image.network(user['profile_picture'], height: 100, width: 100), // Display the profile picture
                ],
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: const Text('Close'),
          ),
        ],
      );
    },
  );
}


  void _navigateToAddTemplate() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CoachAddTemplate(coachId: loggedInCoachId!),
      ),
    );
  }
}

class WorkoutTemplate {
  final int id;
  final String name;
  final int reps;
  final int sets;
  final int timesPerWeek;
  final String notes;
  final int coach_id;
  final String status;
  final int? memberId;

  WorkoutTemplate({
    required this.id,
    required this.name,
    required this.reps,
    required this.sets,
    required this.timesPerWeek,
    required this.notes,
    required this.coach_id,
    required this.status,
    this.memberId,
  });

  factory WorkoutTemplate.fromJson(Map<String, dynamic> json) {
    return WorkoutTemplate(
      id: json['template_id'],
      name: json['name'],
      reps: json['reps'],
      sets: json['sets'],
      timesPerWeek: json['timesPerWeek'],
      notes: json['notes'],
      coach_id: json['coach_id'],
      status: json['status'],
      memberId: json['member_id'],
    );
  }
}
