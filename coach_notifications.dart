import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  _NotificationsScreenState createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  List finishedWorkouts = [];
  bool isLoading = true;
  int? coachId; // Variable to store the coach's ID

  @override
  void initState() {
    super.initState();
    _loadCoachId();  // Load coach ID when the screen initializes
  }

  // Function to load coach ID from SharedPreferences
  Future<void> _loadCoachId() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      coachId = prefs.getInt('coach_id'); // Retrieve coach ID from SharedPreferences
    });

    if (coachId != null) {
      _fetchFinishedWorkouts(coachId!); // Fetch finished workouts for the coach
    } else {
      setState(() {
        isLoading = false;
      });
      print('Coach ID not found');
    }
  }

  // Fetch all finished workouts for the coach's assigned members
  Future<void> _fetchFinishedWorkouts(int coachId) async {
    final url = Uri.parse('https://gymsync.helioho.st/script/get_all_finished_workouts.php?coach_id=$coachId');

    try {
      final response = await http.get(url);
      print('Response Status: ${response.statusCode}'); // Log the status code
      print('Response Body: ${response.body}'); // Log the raw response

      if (response.statusCode == 200) {
        var data = json.decode(response.body);

        if (data['success'] == true && data['data'] is List) {
          setState(() {
            finishedWorkouts = data['data']; // Store the data
            isLoading = false; // Set loading to false once data is retrieved
          });
        } else {
          setState(() {
            isLoading = false;
          });
          print('Error: No finished workouts found or data format is incorrect');
        }
      } else {
        throw Exception('Failed to fetch finished workouts');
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
        title: Text('Workout Notifications'),
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : finishedWorkouts.isEmpty
              ? Center(child: Text('No finished workouts yet'))
              : ListView.builder(
                  itemCount: finishedWorkouts.length,
                  itemBuilder: (context, index) {
                    var workout = finishedWorkouts[index];

                    // Only display workouts with the 'finished' status
                    if (workout['status'] != 'finished') {
                      return SizedBox.shrink(); // If not finished, do not display this item
                    }

                    return Card(
                      margin: EdgeInsets.symmetric(vertical: 10, horizontal: 15),
                      child: ListTile(
                        contentPadding: EdgeInsets.all(12), // Padding around the content
                        title: Text(
                          workout['workout_name'] ?? 'Workout Name',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(height: 4),
                            Text(
                              'Member: ${workout['username'] ?? "Unknown Member"}',
                              style: TextStyle(color: Colors.grey),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Status: ${workout['status']}',
                              style: TextStyle(color: Colors.green, fontStyle: FontStyle.italic),
                            ),
                          ],
                        ),
                        trailing: Icon(
                          Icons.check_circle,
                          color: Colors.green,
                        ),
                        onTap: () {
                          // Optionally handle item tap
                        },
                      ),
                    );
                  },
                ),
    );
  }
}
