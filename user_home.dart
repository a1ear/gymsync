import 'package:flutter/material.dart';
import 'package:awesome_notifications/awesome_notifications.dart'; // Import awesome_notifications
import 'package:shared_preferences/shared_preferences.dart'; // For storing memberId and username
import 'user_login.dart'; // Import your login page
import 'user_profile.dart';
import 'user_workout_progress.dart';
import 'user_suggested_workouts.dart';
import 'user_history.dart';
import 'user_feedback.dart';
import 'user_workout_tracker.dart';
import 'user_finish_workout.dart'; // Import the WorkoutCheckInScreen
import 'package:http/http.dart' as http;
import 'dart:convert';
class UserHome extends StatefulWidget {
  const UserHome({super.key});

  @override
  _UserHomeState createState() => _UserHomeState();
}

class _UserHomeState extends State<UserHome> {
  String _username = 'User';
  int _memberId = 0;

  @override
  void initState() {
    super.initState();
    _loadUsername();
    _checkPendingWorkouts();  // Check for pending workouts on startup
  }

  // Function to load the username and member ID from SharedPreferences
  Future<void> _loadUsername() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _username = prefs.getString('username') ?? 'User';
      _memberId = prefs.getInt('member_id') ?? 0;
    });
  }

  // Function to check if there are pending workouts assigned to the user
  Future<void> _checkPendingWorkouts() async {
    final url = Uri.parse('https://gymsync.helioho.st/script/get_pending_workouts.php?member_id=$_memberId');
    
    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        var data = json.decode(response.body);

        // Check if there are pending workouts
        if (data['success'] == true && data['data'].isNotEmpty) {
          // If there are pending workouts, show the notification banner
          _showNotificationBanner();
        }
      } else {
        throw Exception('Failed to load workouts');
      }
    } catch (e) {
      print('Error: $e');
    }
  }

  // Function to show notification banner
  void _showNotificationBanner() {
  print("Creating notification banner...");

  AwesomeNotifications().createNotification(
    content: NotificationContent(
      id: 10,
      channelKey: 'basic_channel',
      title: 'New Pending Workout Assigned!',
      body: 'You have new workout templates assigned with status "pending". Please check your workouts.',
      notificationLayout: NotificationLayout.Default,
    ),
  );
}


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF42A5F5),
        title: const Text('User Home'),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Colors.deepPurpleAccent.withOpacity(0.0),
              Colors.deepPurpleAccent.withOpacity(0.0),
              Colors.deepPurpleAccent.withOpacity(0.1),
              Colors.deepPurpleAccent.withOpacity(0.2),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 16.0, left: 16.0, right: 16.0),
                  child: Container(
                    height: 180,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      color: const Color(0xFF42A5F5),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Welcome Back, $_username!',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Start a new workout or track your progress.',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            '"The only bad workout is the one that didn’t happen."',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                // Action buttons section
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Column(
                    children: [
                      _buildActionButton("Coach Feedback", Icons.feedback, () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => UserFeedback(memberId: _memberId),
                          ),
                        );
                      }),
                      const SizedBox(height: 16),
                      _buildActionButton("User Stats", Icons.show_chart, () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => WorkoutProgress(),
                          ),
                        );
                      }),
                      const SizedBox(height: 16),
                      _buildActionButton("Templates", Icons.fitness_center, () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => UserSuggestedWorkouts(),
                          ),
                        );
                      }),
                      const SizedBox(height: 16),
                      _buildActionButton("Progress Tracker", Icons.track_changes, () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => WorkoutTracker(),
                          ),
                        );
                      }),
                      const SizedBox(height: 16),
                      _buildActionButton("Workouts", Icons.notes_outlined, () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => UserFinishWorkout(memberId: _memberId),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(
                color: Color(0xFF42A5F5),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 16.0),
                child: Row(
                  children: [
                    const CircleAvatar(
                      radius: 40,
                      child: Icon(Icons.person, size: 40, color: Colors.white),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 20),
                          Text(
                            _username,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.person),
              title: const Text('Profile'),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => UserProfile(),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.history),
              title: const Text('User History'), // Moved here
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => UserHistory(),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.exit_to_app),
              title: const Text('Logout'),
              onTap: _logout,
            ),
          ],
        ),
      ),
    );
  }

  // Action button builder
  Widget _buildActionButton(String title, IconData icon, VoidCallback onPressed) {
    return Container(
      width: double.infinity,
      height: 80,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            spreadRadius: 2,
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 40, color: Color(0xFF42A5F5)),
            const SizedBox(width: 16),
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Logout function
  Future<void> _logout() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.clear(); // Clear saved data
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => UserLogin()),
    );
  }
}