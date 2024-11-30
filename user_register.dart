import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert'; // For converting response
import 'mainscreen.dart';
import 'package:intl/intl.dart'; // For date formatting
import 'package:flutter/services.dart'; // For TextInputFormatter

class UserRegisterPage extends StatelessWidget {
  // Controllers to capture the input data
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController birthdayController = TextEditingController();
  final TextEditingController sexController = TextEditingController();
  final TextEditingController goalController = TextEditingController();
  final TextEditingController heightController = TextEditingController();
  final TextEditingController weightController = TextEditingController();

  static const String baseURL = 'http://gymsync.helioho.st';

  UserRegisterPage({super.key}); // Base URL

  // Function to handle form submission
  Future<void> registerUser(BuildContext context) async {
    var url = Uri.parse('$baseURL/script/user_register.php'); // Change to your server's URL

    // Prepare data
    var data = {
      'username': usernameController.text,
      'email': emailController.text,
      'password': passwordController.text,
      'birthday': birthdayController.text,
      'sex': sexController.text,
      'goal': goalController.text,
      'height': heightController.text, // Ensure this is a decimal
      'weight': weightController.text, // Ensure this is a decimal
    };

    // Send the HTTP POST request
    var response = await http.post(url, body: data);

    if (response.statusCode == 200) {
      var jsonResponse = json.decode(response.body);
      if (jsonResponse['status'] == 'success') {
        // Clear the input fields
        usernameController.clear();
        emailController.clear();
        passwordController.clear();
        birthdayController.clear();
        sexController.clear();
        goalController.clear();
        heightController.clear();
        weightController.clear();

        // Show success message and navigate to the main screen
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Registration successful!')),
        );

        // Show a dialog
        showDialog(
          context: context,
          builder: (context) {
            return AlertDialog(
              title: const Text('Registration Successful'),
              content: const Text('You have been successfully registered.'),
              actions: <Widget>[
                TextButton(
                  child: const Text('OK'),
                  onPressed: () {
                    Navigator.of(context).pop(); // Close the dialog
                    // Navigate to the MainScreen after the dialog
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const MainScreen()),
                    );
                  },
                ),
              ],
            );
          },
        );
      } else {
        // Handle failure (e.g., show a snackbar)
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(jsonResponse['message'])),
        );
      }
    } else {
      // Handle server errors
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Server error. Please try again later.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const SizedBox(height: 20),
              Image.asset(
                'assets/login_img.jpg', // Path to your login image
                width: 334, // Set width
                height: 72, // Set height
              ),
              const SizedBox(height: 20),
              const Text(
                "Username",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: usernameController,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: 'Enter your username',
                ),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                "Email",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: emailController,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: 'Enter your email',
                ),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                "Password",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: passwordController,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: 'Enter your password',
                ),
                obscureText: true,
              ),
              const SizedBox(height: 20),
              const Text(
                "Birthday",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: birthdayController,
                readOnly: true, // Make the field read-only
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: 'Select your birthday',
                ),
                onTap: () async {
                  DateTime? pickedDate = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime(1900), // Start from the year 1900
                    lastDate: DateTime(2100), // End date in the future
                  );
                  if (pickedDate != null) {
                    // Format the selected date and set it to the controller
                    birthdayController.text = DateFormat('yyyy-MM-dd').format(pickedDate);
                  }
                },
              ),
              const SizedBox(height: 20),
              const Text(
                "Sex",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: sexController,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: 'Enter your sex',
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                "Goal",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: goalController,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: 'Enter your goal',
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                "Height (in cm)", // Specify unit
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: heightController,
                keyboardType: TextInputType.numberWithOptions(decimal: true), // Allow decimal input
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')), // Allow numbers and decimal
                ],
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: 'Enter your height',
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                "Initial Weight (in kg)", // Specify unit
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: weightController,
                keyboardType: TextInputType.numberWithOptions(decimal: true), // Allow decimal input
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')), // Allow numbers and decimal
                ],
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: 'Enter your initial weight',
                ),
              ),
              const SizedBox(height: 30),
              GestureDetector(
                onTap: () {
                  registerUser(context);
                },
                child: Container(
                  width: 260,
                  height: 66,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    color: Colors.black,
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
            ],
          ),
        ),
      ),
    );
  }
}
