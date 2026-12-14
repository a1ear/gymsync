import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'user_suggested_workouts.dart'; // Import your UserSuggestedWorkouts page

class UserNotificationsScreen extends StatefulWidget {
  const UserNotificationsScreen({super.key});

  @override
  _UserNotificationsScreenState createState() => _UserNotificationsScreenState();
}

class _UserNotificationsScreenState extends State<UserNotificationsScreen> {
  List pendingWorkouts = [];
  bool isLoading = true;
  int? memberId;

  @override
  void initState() {
    super.initState();
    _loadMemberId();  // Load member ID when the screen initializes
  }

  // Function to load member ID from SharedPreferences
  Future<void> _loadMemberId() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      memberId = prefs.getInt('member_id'); // Retrieve member ID from SharedPreferences
    });

    if (memberId != null) {
      _fetchPendingWorkouts(memberId!); // Fetch pending workouts for the user
    } else {
      setState(() {
        isLoading = false;
      });
      print('Member ID not found');
    }
  }

  // Fetch all pending workouts for the user
  Future<void> _fetchPendingWorkouts(int memberId) async {
    final url = Uri.parse('https://gymsync.helioho.st/script/get_pending_workouts.php?member_id=$memberId');

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        var data = json.decode(response.body);

        if (data['success'] == true && data['data'] is List) {
          setState(() {
            pendingWorkouts = data['data']; // Store the data
            isLoading = false; // Set loading to false once data is retrieved
          });
        } else {
          setState(() {
            isLoading = false;
          });
          print('Error: No pending workouts found or data format is incorrect');
        }
      } else {
        throw Exception('Failed to fetch pending workouts');
      }
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      print('Error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pending Workouts'),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : pendingWorkouts.isEmpty
              ? const Center(child: Text('No pending workouts available'))
              : ListView.builder(
                  itemCount: pendingWorkouts.length,
                  itemBuilder: (context, index) {
                    var workout = pendingWorkouts[index];

                    return GestureDetector(
                      onTap: () {
                        // Navigate to the UserSuggestedWorkouts screen when the container is tapped
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => UserSuggestedWorkouts(),
                          ),
                        );
                      },
                      child: Card(
                        margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 15),
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(12),
                          title: Text(
                            workout['name'] ?? 'No Workout Name',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                          ),
                          subtitle: Text(
                            'Assigned by: ${workout['username'] ?? "Unknown Coach"}',
                            style: const TextStyle(color: Colors.grey),
                          ),
                          trailing: const Icon(
                            Icons.notifications_active,
                            color: Colors.blue,
                          ),
                          onTap: () {
                            // Optionally handle item tap
                          },
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
