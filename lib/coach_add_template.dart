import 'package:flutter/material.dart';
import 'package:gymsync/coach_manage_template.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'member_selection.dart'; // Import the member selection screen

class WorkoutTemplate {
  final String name;
  final int reps;
  final int sets;
  final int timesPerWeek;
  final String notes;
  final int coachId;
  final int memberId;

  WorkoutTemplate({
    required this.name,
    required this.reps,
    required this.sets,
    required this.timesPerWeek,
    required this.notes,
    required this.coachId,
    required this.memberId,
  });
}

class CoachAddTemplate extends StatefulWidget {
  final int coachId;

  const CoachAddTemplate({Key? key, required this.coachId}) : super(key: key);

  @override
  _CoachAddTemplateState createState() => _CoachAddTemplateState();
}

class _CoachAddTemplateState extends State<CoachAddTemplate> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _repsController = TextEditingController();
  final TextEditingController _setsController = TextEditingController();
  final TextEditingController _timesPerWeekController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  
  int? selectedMemberId;
  String? selectedMemberName;

  final String apiUrl = "https://gymsync.helioho.st/script/workout_templates.php";

@override
Widget build(BuildContext context) {
  return Scaffold(
    appBar: AppBar(
      title: const Text('Add Workout Template'),
      backgroundColor: Colors.blueAccent,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back),
        onPressed: () {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => CoachTemplate(), // Replace with CoachHome
            ),
          );
        },
      ),
    ),
    body: Padding(
      padding: const EdgeInsets.all(16.0),
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            _buildTextField(
              controller: _nameController,
              label: 'Workout Name',
              icon: Icons.fitness_center,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter a workout name';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            _buildTextField(
              controller: _repsController,
              label: 'Reps',
              icon: Icons.repeat,
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter the number of reps';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            _buildTextField(
              controller: _setsController,
              label: 'Sets',
              icon: Icons.numbers,
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter the number of sets';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            _buildTextField(
              controller: _timesPerWeekController,
              label: 'Times per Week',
              icon: Icons.schedule,
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter the frequency per week';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            _buildTextField(
              controller: _notesController,
              label: 'Additional Notes',
              icon: Icons.notes,
              validator: (value) {
                return null; // No validation for notes field
              },
            ),
            const SizedBox(height: 16),
            _buildSelectMemberButton(),
            if (selectedMemberName != null) ...[
              const SizedBox(height: 8),
              Text('Selected Member: $selectedMemberName', style: TextStyle(color: Colors.blue)),
            ],
            const SizedBox(height: 32),
            _buildSaveTemplateButton(),
          ],
        ),
      ),
    ),
  );
}


  // Helper method to build form fields
  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: Colors.blueAccent),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        filled: true,
        fillColor: Colors.white,
      ),
      keyboardType: keyboardType,
      validator: validator,
    );
  }

  // Member selection button
  Widget _buildSelectMemberButton() {
    return ElevatedButton.icon(
      onPressed: _selectMember,
      icon: const Icon(Icons.person_add, size: 18),
      label: const Text('Select Member'),
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.blueAccent,
        padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 40.0),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
        ),
        textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
    );
  }

  // Save workout template button
  Widget _buildSaveTemplateButton() {
    return ElevatedButton(
      onPressed: _saveTemplate,
      child: const Text('Save Template'),
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.green,
        padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 40.0),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
        ),
        textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
    );
  }

  void _selectMember() async {
    final memberId = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MemberSelectionScreen(coachId: widget.coachId),
      ),
    );

    if (memberId != null) {
      setState(() {
        selectedMemberId = memberId;
        selectedMemberName = 'Selected Member Name'; // Replace with actual member name
      });
    }
  }

  Future<void> _saveTemplate() async {
    if (_formKey.currentState!.validate()) {
      if (selectedMemberId == null) {
        _showMessage("Error: No member selected.");
        return;
      }

      try {
        final template = WorkoutTemplate(
          name: _nameController.text,
          reps: int.parse(_repsController.text),
          sets: int.parse(_setsController.text),
          timesPerWeek: int.parse(_timesPerWeekController.text),
          notes: _notesController.text,
          coachId: widget.coachId,
          memberId: selectedMemberId!,
        );

        final response = await http.post(
          Uri.parse(apiUrl),
          headers: {"Content-Type": "application/json"},
          body: json.encode({
            "name": template.name,
            "reps": template.reps,
            "sets": template.sets,
            "timesPerWeek": template.timesPerWeek,
            "notes": template.notes,
            "coach_id": template.coachId,
            "member_id": template.memberId,
          }),
        );

        if (response.statusCode == 200) {
          final responseData = json.decode(response.body);
          if (responseData['success']) {
            _showMessage("Template added successfully.");
            Navigator.pop(context, template);
          } else {
            _showMessage(responseData['message']);
          }
        } else {
          _showMessage("Error: Could not save template.");
        }
      } catch (e) {
        _showMessage("Error saving template: ${e.toString()}");
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }
}
