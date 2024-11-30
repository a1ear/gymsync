import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CoachProfile extends StatefulWidget {
  const CoachProfile({super.key});

  @override
  _CoachProfileState createState() => _CoachProfileState();
}

class _CoachProfileState extends State<CoachProfile> {
  String _coachUsername = "";
  String _coachBirthday = "";
  String _coachSex = "";
  String _coachSpecialty = "";
  bool _isLoading = true; // Track loading state

  @override
  void initState() {
    super.initState();
    _loadCoachData();
  }

  // Load coach data with error handling
  Future<void> _loadCoachData() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      setState(() {
        _coachUsername = prefs.getString('username') ?? "";
        _coachBirthday = prefs.getString('birthday') ?? "";
        _coachSex = prefs.getString('sex') ?? "";
        _coachSpecialty = prefs.getString('specialty') ?? "";
        _isLoading = false; // Set loading to false when done
      });
    } catch (e) {
      print("Error loading coach data: $e");
      setState(() {
        _isLoading = false; // Ensure loading is false even on error
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Coach Profile'),
        backgroundColor: Colors.lightBlue[100],
      ),
      body: Center(
        child: _isLoading
            ? CircularProgressIndicator() // Show loading indicator if data is still loading
            : Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircleAvatar(
                      radius: 60,
                      backgroundColor: Colors.lightBlue[100],
                      child: Icon(Icons.person, size: 60, color: Colors.blue[900]),
                    ),
                    SizedBox(height: 20),
                    Text(
                      'Username: $_coachUsername',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 10),
                    Text(
                      'Birthday: $_coachBirthday',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 10),
                    Text(
                      'Sex: $_coachSex',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 10),
                    Text(
                      'Specialty: $_coachSpecialty',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
