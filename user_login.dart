import 'package:flutter/material.dart';
import 'dart:convert'; // For JSON decoding
import 'package:http/http.dart' as http; // For making HTTP requests
import 'package:shared_preferences/shared_preferences.dart'; // Import SharedPreferences
import 'user_home.dart'; // Import the UserHome screen
import 'user_register.dart'; // Import the UserRegister screen

class UserLogin extends StatefulWidget {
  const UserLogin({super.key});

  @override
  _UserLoginState createState() => _UserLoginState();
}

class _UserLoginState extends State<UserLogin> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  // Function to log in the user
  Future<void> _login() async {
    final String apiUrl = "https://gymsync.helioho.st/script/user_login.php"; // Replace with your API URL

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

        print("API Response: ${response.body}"); // Debug the API response

        if (response.statusCode == 200) {
          var data = json.decode(response.body);
          if (data["success"]) {
            await _saveUserData(data); // Save user data to SharedPreferences
            _showLoginSuccessDialog(); // Show success dialog
            
            // Wait for the dialog to close before navigating
            await Future.delayed(const Duration(seconds: 2));
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const UserHome()),
            );
          } else {
            // Login failed, show error message
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(data["message"] ?? "Invalid username or password")),
            );
          }
        } else {
          // Error in API call
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Error logging in")),
          );
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error logging in: $e")),
        );
      }
    } else {
      // Show an error if credentials are empty
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter both username and password')),
      );
    }
  }

  // Function to save user data to SharedPreferences
  Future<void> _saveUserData(Map<String, dynamic> userData) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setInt('member_id', userData['member_id']); // Save member ID
    await prefs.setString('username', userData['username']); // Save username
    await prefs.setString('sex', userData['sex']); // Save sex
    await prefs.setString('email', userData['email']); // Save email
    await prefs.setString('birthday', userData['birthday']); // Save birthday
    await prefs.setString('height', userData['height']); // Save height
    await prefs.setString('weight', userData['weight']); // Save weight

    // Debugging: Check if the data is stored correctly
    int memberId = prefs.getInt('member_id') ?? 0;
    print("Stored Member ID: $memberId");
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
        title: const Text('User Login'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pushReplacementNamed(context, '/mainScreen'); // Navigate back to MainScreen
          },
        ),
      ),
     resizeToAvoidBottomInset: true, // Ensure the body adjusts when the keyboard is shown
    body: SingleChildScrollView(   // Use a scroll view to avoid overflow issues
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,  // Align the content to the top initially
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            const SizedBox(height: 100),  // Add top margin to push the content lower
            Center(
              child: Image.asset(
                'assets/login_img.jpg', // Replace with your image asset path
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
                    color: const Color(0xff597cfe),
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
              const SizedBox(height: 20), // Spacing between buttons
              // Register button
              GestureDetector(
                onTap: () {
                  // Navigate to the User Register page
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => UserRegisterPage()), // Adjust this path
                  );
                },
                child: Container(
                  width: 260,
                  height: 66,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    color: const Color(0xff597cfe), // Change color as needed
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
              // User Login label
              const Text(
                'Login as Member',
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
