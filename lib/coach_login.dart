import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'coach_register.dart'; // Import the CoachRegister screen
import 'coach_home.dart'; // Import the CoachHome screen
import 'package:shared_preferences/shared_preferences.dart'; // Import SharedPreferences

class CoachLogin extends StatefulWidget {
  const CoachLogin({super.key});

  @override
  _CoachLoginState createState() => _CoachLoginState();
}

class _CoachLoginState extends State<CoachLogin> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  // Function to log in the user
  Future<void> _login() async {
    final String apiUrl = "https://gymsync.helioho.st/script/coach_login.php"; 

    String username = _usernameController.text.trim();
    String password = _passwordController.text.trim();

    if (username.isNotEmpty && password.isNotEmpty) {
      try {
        final response = await http.post(
          Uri.parse(apiUrl),
          body: {
            "username": username,
            "password": password,
          },
        );

        if (response.statusCode == 200) {
          var data = json.decode(response.body);
          if (data["success"]) {
            Coach coach = Coach(
              username: data['username'],
              coachId: data['coach_id'],
              birthday: data['birthday'],
              sex: data['sex'],
              specialty: data['specialty'],
            );

            await _saveCoachData(coach);
            _showLoginSuccessDialog(); // Show success dialog
            
            // Wait for the dialog to close before navigating
            await Future.delayed(const Duration(seconds: 2));
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => CoachHome(username: data['username'])),
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(data["message"] ?? "Invalid username or password")),
            );
          }
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Error logging in: ${response.statusCode}")),
          );
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error logging in: $e")),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter both username and password')),
      );
    }
  }

  // Function to save coach data to SharedPreferences
  Future<void> _saveCoachData(Coach coach) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setInt('coach_id', coach.coachId); // Save coach ID
    await prefs.setString('username', coach.username); // Optionally save other data
    await prefs.setString('birthday', coach.birthday);
    await prefs.setString('sex', coach.sex);
    await prefs.setString('specialty', coach.specialty);
  }

  // Function to show a success dialog
  void _showLoginSuccessDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Login Successful'),
          content: const Text('You have logged in successfully!'),
          actions: <Widget>[
            TextButton(
              child: const Text('OK'),
              onPressed: () {
                Navigator.of(context).pop(); // Close the dialog
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Coach Login'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pushReplacementNamed(context, '/mainScreen'); // Navigate back to MainScreen
          },
        ),
      ),
      resizeToAvoidBottomInset: true, // Ensure the body adjusts when the keyboard is shown
      body: SafeArea( // Add SafeArea to avoid UI overlapping with system UI
        child: SingleChildScrollView( // Add SingleChildScrollView to make the UI scrollable
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start, // Align the content to the top initially
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                const SizedBox(height: 100),  // Add top margin to push the content lower
                Center(
                  child: Image.asset(
                    'assets/login_img.jpg', // Use the same image or a different one as needed
                    width: 334,
                    height: 72,
                  ),
                ),
                const SizedBox(height: 30),
                // Username label and text field
                SizedBox(
                  width: 240,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Username",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _usernameController,
                        decoration: InputDecoration(
                          border: OutlineInputBorder(),
                          hintText: 'Enter your username',
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                // Password label and text field
                SizedBox(
                  width: 240,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Password",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _passwordController,
                        obscureText: true,
                        decoration: InputDecoration(
                          border: OutlineInputBorder(),
                          hintText: 'Enter your password',
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),
                // Login button
                GestureDetector(
                  onTap: _login, // Call _login when tapped
                  child: Container(
                    width: 260,
                    height: 66,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      color: const Color(0xff597cfe), // Match the color with UserLogin
                    ),
                    child: const Center(
                      child: Text(
                        'LOGIN',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                // Register button
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => CoachRegisterPage()),
                    );
                  },
                  child: Container(
                    width: 260,
                    height: 66,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      color: const Color(0xff597cfe), // Change color for register button
                    ),
                    child: const Center(
                      child: Text(
                        'REGISTER',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                // Coach Login label
                const Text(
                  'Login as Coach',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class Coach {
  final String username;
  final int coachId;
  final String birthday;
  final String sex;
  final String specialty;

  Coach({
    required this.username,
    required this.coachId,
    required this.birthday,
    required this.sex,
    required this.specialty,
  });

  // You can add a factory constructor to create a Coach object from a JSON object.
  factory Coach.fromJson(Map<String, dynamic> json) {
    return Coach(
      username: json['username'],
      coachId: json['coach_id'],
      birthday: json['birthday'],
      sex: json['sex'],
      specialty: json['specialty'],
    );
  }
}
