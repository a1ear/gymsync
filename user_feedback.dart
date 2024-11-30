import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class UserFeedback extends StatefulWidget {
  final int memberId; // ID of the member to fetch feedback for

  const UserFeedback({super.key, required this.memberId});

  @override
  _UserFeedbackState createState() => _UserFeedbackState();
}

class _UserFeedbackState extends State<UserFeedback> {
  List<Feedback> _feedbackList = []; // List to hold feedback data

  @override
  void initState() {
    super.initState();
    _fetchFeedback(); // Fetch feedback when the screen is initialized
  }

  Future<void> _fetchFeedback() async {
    try {
      final response = await http.get(
        Uri.parse('https://gymsync.helioho.st/script/get_feedback.php?member_id=${widget.memberId}'),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        setState(() {
          _feedbackList = data.map((item) => Feedback.fromJson(item)).toList();
        });
      } else {
        print('Failed to load feedback: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching feedback: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Feedback'),
        backgroundColor: Color(0xFF42A5F5), // Blue color for the AppBar
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: _feedbackList.isNotEmpty
            ? ListView.builder(
                itemCount: _feedbackList.length,
                itemBuilder: (context, index) {
                  return _buildFeedbackCard(_feedbackList[index]);
                },
              )
            : Center(child: CircularProgressIndicator()), // Loading state
      ),
    );
  }

  // Build a modern card for each feedback item
  Widget _buildFeedbackCard(Feedback feedback) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10),
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.0),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            spreadRadius: 2,
            blurRadius: 5,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title and template name
          Row(
            children: [
              Icon(Icons.comment, color: Colors.blue[600], size: 22),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  feedback.templateName,
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  overflow: TextOverflow.ellipsis, // Prevent long text from overflowing
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          
          // Feedback message
          Text(
            feedback.message,
            style: TextStyle(fontSize: 16, color: Colors.grey[700]),
            maxLines: 3,
            overflow: TextOverflow.ellipsis, // Limit the message preview to 3 lines
          ),
          const SizedBox(height: 8),
          
          // Username
          Text(
            'From: ${feedback.username ?? 'Unknown'}',
            style: TextStyle(fontSize: 14, color: Colors.blue[600]),
          ),
          const SizedBox(height: 8),

          // Show the details when tapped
          TextButton(
            onPressed: () {
              _showFeedbackDetailsDialog(feedback); // Show detailed feedback in a dialog
            },
            child: Text(
              'View Details',
              style: TextStyle(color: Colors.blue[600], fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }

  // Show a dialog with detailed feedback information
  void _showFeedbackDetailsDialog(Feedback feedback) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Feedback Details'),
          content: Text(feedback.message),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Close the dialog
              },
              child: Text('Close'),
            ),
          ],
        );
      },
    );
  }
}

// Model class for Feedback
class Feedback {
  final int id;
  final int coachId;
  final String templateName;
  final String? username;
  final String message;

  Feedback({
    required this.id,
    required this.coachId,
    required this.templateName,
    this.username,
    required this.message,
  });

  factory Feedback.fromJson(Map<String, dynamic> json) {
    return Feedback(
      id: json['id'],
      coachId: json['coach_id'],
      templateName: json['template_name'] ?? 'N/A',
      username: json['username'],
      message: json['message'] ?? 'No message provided',
    );
  }
}
