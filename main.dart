import 'package:flutter/material.dart';
import 'mainscreen.dart'; // Main screen
import 'coach_login.dart'; // Import your login page
import 'coach_profile.dart'; // Import your coach profile page
import 'package:awesome_notifications/awesome_notifications.dart'; // Import awesome notifications


void main() {
  runApp(const MyApp());
   AwesomeNotifications().initialize(
        'resource://drawable/res_app_icon',
    [
      NotificationChannel(
        channelKey: 'basic_channel',
        channelName: 'Basic notifications',
        channelDescription: 'Notification channel for basic notifications',
        defaultColor: Color(0xFF9D50DD),
        ledColor: Colors.white,
      ),
    ],
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false, // Hides the debug banner
      title: 'GymSync',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color.fromARGB(255, 99, 57, 171)),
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
