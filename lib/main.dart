import 'package:flutter/material.dart';
import 'mainscreen.dart'; // Main screen
import 'coach_login.dart'; // Import your login page
import 'coach_profile.dart'; // Import your coach profile page

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false, // Hides the debug banner
      title: 'GymSync',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const MainScreen(), // Set MainScreen as the home screen
      routes: {
        '/login': (context) => const CoachLogin(), // Define the login route
        '/coachProfile': (context) =>  CoachProfile(), // Define the coach profile route
        // Add other routes here as needed
      },
      onUnknownRoute: (settings) {
        return MaterialPageRoute(builder: (context) => const MainScreen()); // Optional fallback route
      },
    );
  }
}
