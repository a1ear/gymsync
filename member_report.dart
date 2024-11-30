import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart'; // For accessing logged-in member details

class MemberReportPage extends StatefulWidget {
  const MemberReportPage({super.key});

  @override
  _MemberReportPageState createState() => _MemberReportPageState();
}

class _MemberReportPageState extends State<MemberReportPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _descriptionController = TextEditingController();

  String? _selectedReportType;
  final String _status = 'Pending';

  final List<String> _reportTypes = ['Coach Report', 'Request for Change', 'Problem Report'];
  
  int? _loggedInMemberId;
  
  @override
  void initState() {
    super.initState();
    _fetchLoggedInMemberId(); // Fetch logged-in member ID
  }

  // Fetch the logged-in member ID dynamically from SharedPreferences
  Future<void> _fetchLoggedInMemberId() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _loggedInMemberId = prefs.getInt('member_id'); // Get member ID from SharedPreferences
    });
  }

  // Function to submit the report to the server
  Future<void> _submitReport() async {
    if (_formKey.currentState!.validate()) {
      if (_loggedInMemberId == null) {
        // Ensure member ID is not null
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: Member ID not found')));
        return;
      }

      final response = await http.post(
        Uri.parse('https://gymsync.helioho.st/script/member_report.php'), // Replace with your API endpoint
        headers: {"Content-Type": "application/json"},
        body: json.encode({
          'member_id': _loggedInMemberId, // Use dynamic member ID
          'report_type': _selectedReportType,
          'description': _descriptionController.text,
          'status': _status,
        }),
      );

      final responseData = json.decode(response.body);

      if (responseData['success']) {
        // Show a success message
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Report submitted successfully!')));
      } else {
        // Show an error message
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: ${responseData['message']}')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Member Report'),
        backgroundColor: const Color(0xFF42A5F5), // Blue color
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context); // Go back to the previous screen
          },
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Report Type Dropdown
              const Text(
                'Report Type:',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              DropdownButtonFormField<String>(
                value: _selectedReportType,
                items: _reportTypes.map((String reportType) {
                  return DropdownMenuItem<String>(
                    value: reportType,
                    child: Text(reportType),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedReportType = value;
                  });
                },
                validator: (value) => value == null ? 'Please select a report type' : null,
                decoration: const InputDecoration(
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 20),

              // Description Text Field
              const Text(
                'Description:',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              TextFormField(
                controller: _descriptionController,
                maxLines: 5,
                decoration: const InputDecoration(
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(),
                  hintText: 'Enter details of your report...',
                ),
                validator: (value) => value == null || value.isEmpty ? 'Please provide a description' : null,
              ),
              const SizedBox(height: 20),

              // Submit Button
              ElevatedButton(
                onPressed: _submitReport,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF42A5F5), // Blue color
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text(
                  'Submit Report',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
