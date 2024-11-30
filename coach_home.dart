import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'coach_feedback.dart'; // Import the CoachFeedback page
import 'coach_manage_template.dart'; // Import the CoachTemplate page
import 'coach_assigned_users.dart'; // Import the AssignedUsers page
import 'coach_profile.dart'; // Import the CoachProfile page
import 'coach_notifications.dart'; // Import the NotificationsScreen page

class CoachHome extends StatefulWidget {
  final String? username;

  const CoachHome({super.key, this.username});

  @override
  _CoachHomeState createState() => _CoachHomeState();
}

class _CoachHomeState extends State<CoachHome> {
  String _username = 'Coach'; // Default text if username not found

  @override
  void initState() {
    super.initState();
    _loadUsername();
  }

  Future<void> _loadUsername() async {
    if (widget.username != null && widget.username!.isNotEmpty) {
      setState(() {
        _username = widget.username!; // Set the passed username
      });
    } else {
      final prefs = await SharedPreferences.getInstance();
      setState(() {
        _username = prefs.getString('username') ?? 'Coach'; // Get username or default to 'Coach'
      });
    }
  }

  // Logout function
  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear(); // Clear all stored preferences

    try {
      final response = await http.get(Uri.parse('https://gymsync.helioho.st/script/logout.php'));

      if (response.statusCode == 200) {
        Navigator.of(context).pushReplacementNamed('/login'); // Navigate to login page
      } else {
        print('Logout failed: ${response.statusCode}');
      }
    } catch (e) {
      print('Error logging out: $e');
    }
  }

  // Navigate to CoachFeedback screen with the dynamic coachId
  Future<void> _navigateToCoachFeedback(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    int? coachId = prefs.getInt('coach_id'); // Retrieve the coach ID from SharedPreferences

    if (coachId != null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => CoachFeedback(coachId: coachId), // Pass the dynamically fetched coachId
        ),
      );
    } else {
      // Handle error if coachId is not found (e.g., not logged in)
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Coach not logged in')),
      );
    }
  }

  // Navigate to the Notifications screen
  void _navigateToNotifications(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => NotificationsScreen(), // Navigate to NotificationsScreen
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Color(0xFF42A5F5), // Hex color code
        title: const Text('Coach Home'),
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu),
            onPressed: () {
              Scaffold.of(context).openDrawer();
            },
          ),
        ),
        actions: [
          // Add notifications icon in AppBar
          IconButton(
            icon: const Icon(Icons.notifications),
            onPressed: () {
              _navigateToNotifications(context); // Navigate to Notifications screen
            },
          ),
        ],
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
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              // Banner section with an inspirational quote
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Container(
                  width: double.infinity, // Ensure it stretches across the screen
                  height: 180, // Keep the height consistent with design
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    color: Colors.blue, // Same blue color as buttons
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Welcome Coach, $_username!',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '"The only way to do great work is to love what you do." - Steve Jobs',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 18,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              // Navigation buttons placed in a column without excess space
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Column(
                  children: [
                    _buildNavigationButton(
                      context,
                      title: 'Assigned Members',
                      icon: Icons.group,
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => AssignedUsers(),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 16), // Space between buttons
                    _buildNavigationButton(
                      context,
                      title: 'Manage Template',
                      icon: Icons.create,
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const CoachTemplate(),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 16), // Space between buttons
                    _buildNavigationButton(
                      context,
                      title: 'Create Feedback',
                      icon: Icons.feedback,
                      onPressed: () {
                        _navigateToCoachFeedback(context); // Navigate with dynamic coachId
                      },
                    ),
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
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 40,
                    child: Icon(Icons.person, size: 40, color: Colors.white), // Use the user icon for the coach
                  ),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _username,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.account_circle),
              title: const Text('Profile'),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => CoachProfile(),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Logout'),
              onTap: () {
                _logout(); // Call the logout function
              },
            ),
          ],
        ),
      ),
    );
  }

  // Navigation button builder with icon
  Widget _buildNavigationButton(BuildContext context, {required String title, required IconData icon, required VoidCallback onPressed}) {
    return Container(
      width: double.infinity, // Full width for the buttons
      height: 100, // Button height
      decoration: BoxDecoration(
        color: Colors.blue, 
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withOpacity(0.5),
            spreadRadius: 2,
            blurRadius: 8,
            offset: const Offset(0, 3), // Shadow for the button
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
            Icon(icon, size: 40, color: Colors.white), // Updated icon color
            const SizedBox(width: 16),
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
