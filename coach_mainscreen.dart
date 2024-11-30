import 'package:flutter/material.dart';
import 'mainscreen.dart'; 
import 'coach_register.dart';

class CoachMainScreen extends StatelessWidget {
  const CoachMainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Image.asset(
              'assets/gymsync.png', // Ensure this path matches the asset's location
              width: 281,
              height: 220,
            ),
            const SizedBox(height: 20),
            const Text(
              "WELCOME COACH!",
              style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 30),
            // Removed the LOGIN button
            const SizedBox(height: 20),
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => CoachRegisterPage()), // Navigate -> CoachRegisterPage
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
            const SizedBox(height: 92),
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const MainScreen()), // Navigate -> MainScreen
                );
              },
              child: const Text(
                'USER?',
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
