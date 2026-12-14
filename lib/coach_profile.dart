import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class CoachProfile extends StatefulWidget {
  const CoachProfile({super.key});

  @override
  _CoachProfileState createState() => _CoachProfileState();
}

class _CoachProfileState extends State<CoachProfile> {
  String _coachUsername = "";
  String _coachBirthday = "";
  String _coachSex = "";
  String _coachSpecialty = "";
  bool _isLoading = true;
  File? _image;
  String _coachProfilePicture = "";
  String _errorMessage = "";
  int _coachid = 0;

  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _loadCoachData();
  }

  // Load coach data with error handling
  Future<void> _loadCoachData() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      setState(() {
        _coachUsername = prefs.getString('username') ?? "";
        _coachBirthday = prefs.getString('birthday') ?? "";
        _coachSex = prefs.getString('sex') ?? "";
        _coachSpecialty = prefs.getString('specialty') ?? "";
        _coachProfilePicture = prefs.getString('coach_profile_picture') ?? "";
        _coachid = prefs.getInt('coach_id') ?? 0;
        _isLoading = false;
      });

      // Fetch profile picture if it's not cached in SharedPreferences
      if (_coachProfilePicture.isEmpty) {
        await _fetchCoachProfilePicture();
      }
    } catch (e) {
      print("Error loading coach data: $e");
      setState(() {
        _isLoading = false;
        _errorMessage = "Error loading coach data: $e";
      });
    }
  }

  // Fetch coach profile picture from the server
 // Fetch coach profile picture from the server
Future<void> _fetchCoachProfilePicture() async {
  final url = Uri.parse('https://gymsync.helioho.st/script/get_coach_profile_picture.php?coach_id=$_coachid');
  try {
    final response = await http.get(url);
    if (response.statusCode == 200) {
      final jsonResponse = json.decode(response.body);
      if (jsonResponse['success'] == true) {
        String profilePicture = jsonResponse['profile_picture'] ?? "";

        // Check if the profile picture URL is relative or absolute
        if (profilePicture.isNotEmpty && !profilePicture.startsWith('http')) {
          // If it's a relative path, prepend the base URL
          profilePicture = 'https://gymsync.helioho.st$profilePicture';
        }

        setState(() {
          _coachProfilePicture = profilePicture;
        });
        await _saveCoachProfilePicture(_coachProfilePicture);
      } else {
        print("Error fetching profile picture: ${jsonResponse['message']}");
      }
    } else {
      print("Failed to fetch coach profile picture. Status Code: ${response.statusCode}");
    }
  } catch (e) {
    print("Error fetching coach profile picture: $e");
  }
}

  // Save coach profile picture URL to SharedPreferences
  Future<void> _saveCoachProfilePicture(String imageUrl) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('coach_profile_picture', imageUrl);
  }

  // Upload coach profile picture to server
  Future<void> _uploadImageToServer() async {
    if (_image == null) return;

    final url = Uri.parse('https://gymsync.helioho.st/script/upload_coach_profile_picture.php');
    final request = http.MultipartRequest('POST', url);

    // Send image file as a multipart
    request.files.add(await http.MultipartFile.fromPath('profile_picture', _image!.path));

    // Send coach ID as an integer (ensure it is converted properly to a string when sending)
    request.fields['coach_id'] = _coachid.toString();

    try {
      final response = await request.send();
      final responseData = await response.stream.toBytes();
      final responseString = utf8.decode(responseData);

      if (response.statusCode == 200) {
        final jsonResponse = json.decode(responseString);
        if (jsonResponse['success'] == true) {
          setState(() {
            _coachProfilePicture = jsonResponse['profile_picture'] ?? "";
          });
          await _saveCoachProfilePicture(_coachProfilePicture);
        } else {
          print("Error: ${jsonResponse['message']}");
        }
      } else {
        print("Failed to upload image. Status Code: ${response.statusCode}");
      }
    } catch (e) {
      print("Error uploading image: $e");
    }
  }

  // Pick image from gallery
  Future<void> _pickImage() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _image = File(pickedFile.path);
      });
      await _uploadImageToServer();
    }
  }

  Widget _buildProfileDetail(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Icon(icon, color: Colors.blue, size: 24),
          const SizedBox(width: 12),
          Text(
            label,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: Colors.blueGrey),
          ),
          const Spacer(),
          Text(
            value,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w400),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Coach Profile'),
        backgroundColor: const Color(0xFF42A5F5),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage.isNotEmpty
              ? Center(child: Text(_errorMessage))
              : SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        Stack(
                          children: [
                          CircleAvatar(
  radius: 80,
  backgroundColor: Colors.white,
  child: _coachProfilePicture.isNotEmpty
      ? Image.network(
          _coachProfilePicture, // Correct URL returned from PHP
          fit: BoxFit.cover,
          width: 160, // Adjust the size
          height: 160, // Adjust the size
        )
      : const Icon(
          Icons.person,
          size: 80,
          color: Color.fromARGB(255, 0, 53, 132),
        ),
),
                            Positioned(
                              bottom: 0,
                              right: 0,
                              child: IconButton(
                                icon: const Icon(Icons.edit, color: Colors.white),
                                onPressed: _pickImage,
                                iconSize: 30,
                                color: Colors.blue,
                                padding: const EdgeInsets.all(8),
                                splashRadius: 25,
                                tooltip: 'Upload Profile Picture',
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton(
                          onPressed: _pickImage,
                          child: const Text('Upload Profile Picture'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue,
                            padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 12),
                            textStyle: const TextStyle(fontSize: 16),
                          ),
                        ),
                        const SizedBox(height: 20),
                        _buildProfileDetail('Username', _coachUsername, Icons.account_circle),
                        _buildProfileDetail('Birthday', _coachBirthday, Icons.calendar_today),
                        _buildProfileDetail('Sex', _coachSex, Icons.wc),
                        _buildProfileDetail('Specialty', _coachSpecialty, Icons.school),
                        const SizedBox(height: 30),
                      ],
                    ),
                  ),
                ),
    );
  }
}
