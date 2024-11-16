import 'package:flutter/material.dart';
import 'user_login.dart';
import 'coach_login.dart';

class MainScreen extends StatelessWidget {
  const MainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Image.asset(
              'assets/gymsync.png', // Ensure this path is correct
              width: 281, 
              height: 220, 
            ),
            const SizedBox(height: 20), // Space between image and text
            const Text(
              "WELCOME!",
              style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 30), // Space between text and login buttons
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const UserLogin()), // Navigate -> User LoginPage
                );
              },
              child: Container(
                width: 260,
                height: 66,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  color: const Color(0xff597cfe), 
                ),
                child: const Center(
                  child: Text(
                    'USER LOGIN',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white, 
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20), // Space between login buttons
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const CoachLogin()), // Navigate -> Coach LoginPage
                );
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
                    'COACH LOGIN',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 92),
          ],
        ),
      ),
    );
  }
}
