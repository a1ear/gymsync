import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'coach_view_user_progress.dart'; // Import the WorkoutProgressPage

class AssignedUsers extends StatefulWidget {
  const AssignedUsers({super.key});

  @override
  _AssignedUsersState createState() => _AssignedUsersState();
}

class _AssignedUsersState extends State<AssignedUsers> {
  List<Map<String, dynamic>> assignedUsers = [];
  bool _isLoading = true;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _fetchAssignedUsers(); // Fetch assigned users when the widget initializes
  }

  // Function to fetch assigned users from the backend
  Future<void> _fetchAssignedUsers() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    int? coachId = prefs.getInt('coach_id'); // Ensure you store coach ID correctly

    if (coachId == null) {
      setState(() {
        _errorMessage = 'Coach not logged in.';
        _isLoading = false;
      });
      return;
    }

    final response = await http.get(
      Uri.parse('https://gymsync.helioho.st/script/get_assigned_users.php?coach_id=$coachId'), // Send the retrieved coachId
    );

    // Debug log to see the response
    print('Response status: ${response.statusCode}');
    print('Response body: ${response.body}');
    print('Retrieved Coach ID: $coachId'); // Check the retrieved coachId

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
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Assigned Users'), // AppBar title
        backgroundColor: Color(0xFF42A5F5),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Colors.blue.withOpacity(0.0),
              Colors.blue.withOpacity(0.1),
              Colors.blue.withOpacity(0.2),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: _isLoading
            ? const Center(child: CircularProgressIndicator()) // Loading spinner
            : _errorMessage.isNotEmpty
                ? Center(child: Text(_errorMessage)) // Error message
                : ListView.builder(
                    itemCount: assignedUsers.length, // Number of assigned users
                    itemBuilder: (context, index) {
                      return _buildUserCard(assignedUsers[index]); // Build user card for each user
                    },
                  ),
      ),
    );
  }

  // Widget to build the user card
  Widget _buildUserCard(Map<String, dynamic> user) {
    return GestureDetector(
      onTap: () {
        // Navigate to the WorkoutProgressPage when the user card is tapped
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => WorkoutProgressPage(memberId: user['member_id']),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.2),
              spreadRadius: 2,
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ListTile(
          contentPadding: const EdgeInsets.all(16.0),
          leading: const Icon(
            Icons.account_circle, // User icon to indicate the user
            color: Color(0xFF42A5F5), // Blue color
            size: 40, // Icon size
          ),
          title: Text(
            user['username'] ?? 'Unknown', // Display username
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Goal: ${user['goal'] ?? 'N/A'}', style: TextStyle(color: Colors.grey[600])),
              const SizedBox(height: 4),
              Text('Height: ${user['height'] ?? 'N/A'} cm', style: TextStyle(color: Colors.grey[600])),
              const SizedBox(height: 4),
              Text('Weight: ${user['weight'] ?? 'N/A'} kg', style: TextStyle(color: Colors.grey[600])),
            ],
          ),
          trailing: const Icon(
            Icons.arrow_forward_ios,
            color: Color(0xFF42A5F5),
          ),
        ),
      ),
    );
  }
}
