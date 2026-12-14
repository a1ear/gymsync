import 'package:flutter/material.dart';
import 'package:awesome_notifications/awesome_notifications.dart'; // Import awesome_notifications
import 'package:gymsync/member_report.dart';
import 'package:gymsync/user_finish_workout.dart';
import 'package:gymsync/user_history.dart';
import 'package:gymsync/user_login.dart';
import 'package:gymsync/user_notifications.dart';
import 'package:gymsync/user_profile.dart';
import 'package:gymsync/user_suggested_workouts.dart';
import 'package:gymsync/user_workout_progress.dart';
import 'package:gymsync/user_workout_tracker.dart';
import 'package:shared_preferences/shared_preferences.dart'; // For storing memberId and username
import 'user_feedback.dart'; // Import your feedback page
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
  String? _profilePictureUrl;

  @override
  void initState() {
    super.initState();
    _loadUsername();
    _checkPendingWorkouts();  // Check for pending workouts on startup
  }


 Future<void> _loadUsername() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _username = prefs.getString('username') ?? 'User';
      _memberId = prefs.getInt('member_id') ?? 0;

      // Load cached profile picture from SharedPreferences
      
      // If no cached picture, fetch it from the server
      if (_profilePictureUrl == null || _profilePictureUrl!.isEmpty) {
        _fetchProfilePictureUrl(_memberId);
      }
    });
  }

  Future<void> _fetchProfilePictureUrl(int memberId) async {
    final url = Uri.parse('https://gymsync.helioho.st/script/get_profile_picture.php?member_id=$memberId');

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);
        if (jsonResponse['success'] == true) {
          setState(() {
            _profilePictureUrl = jsonResponse['profile_picture'];
          });
          await _saveProfilePicture(memberId.toString(), _profilePictureUrl!);
        } else {
          print("Error fetching profile picture: ${jsonResponse['message']}");
        }
      } else {
        print("Failed to fetch image. Status Code: ${response.statusCode}");
      }
    } catch (e) {
      print("Error fetching profile picture: $e");
    }
  }


  Future<void> _saveProfilePicture(String memberId, String imageUrl) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('profile_picture_$memberId', imageUrl);
  }

  Future<String?> _getCachedProfilePicture(String memberId) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('profile_picture_$memberId');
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
        title: const Text('Home'),
        actions: [
          IconButton(
            icon: Icon(Icons.notifications),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => UserNotificationsScreen(),
                ),
              );
            }, // Trigger notification on button press
          ),
        ],
      ),
      body: SafeArea(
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
                          builder: (context) => WorkoutProgress(), // Redirect to profile page
                        ),
                      );
                    }),
                    const SizedBox(height: 16),
                    _buildActionButton("Templates", Icons.list_alt, () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => UserSuggestedWorkouts(),
                        ),
                      );
                    }),
                    const SizedBox(height: 16),
                    _buildActionButton("Workouts", Icons.fitness_center, () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => UserFinishWorkout(memberId: _memberId),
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
                  ],
                ),
              ),
            ],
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
                    _profilePictureUrl == null
                        ? const CircleAvatar(
                            radius: 40,
                            child: Icon(Icons.person, size: 40, color: Colors.white),
                          )
                        : CircleAvatar(
                            radius: 40,
                            backgroundImage: NetworkImage(_profilePictureUrl!),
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
              title: const Text('User History'),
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
              leading: const Icon(Icons.report),
              title: const Text('Reports'),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => MemberReportPage(),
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

  Future<void> _logout() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    
    // Clear only the session or user data, not profile-related data
    await prefs.remove('username');
    await prefs.remove('birthday');
    await prefs.remove('sex');
    await prefs.remove('goal');
    await prefs.remove('weight');
    // Do not remove 'profile_picture_url'

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => UserLogin()),
    );
  }
}
