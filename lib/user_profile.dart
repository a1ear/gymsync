import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

class UserProfile extends StatefulWidget {
  const UserProfile({super.key});

  @override
  _UserProfileState createState() => _UserProfileState();
}

class _UserProfileState extends State<UserProfile> {
  String _username = '';
  String _birthday = '';
  String _sex = '';
  String _goal = '';
  double _initialWeight = 0;
  bool _isLoading = true;
  File? _image;
  String? _profilePicture;
  String _errorMessage = '';

  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    int memberId = prefs.getInt('member_id') ?? 0;

    try {
      setState(() {
        _username = prefs.getString('username') ?? '';
        _birthday = prefs.getString('birthday') ?? '';
        _sex = prefs.getString('sex') ?? '';
        _goal = prefs.getString('goal') ?? ''; // Fix goal field
        _initialWeight = double.tryParse(prefs.getString('weight') ?? '0') ?? 0;
      });

      // Load cached profile picture
      _profilePicture = await _getCachedProfilePicture(memberId.toString());

      // Fetch from server if not cached
      if (_profilePicture == null || _profilePicture!.isEmpty) {
        await _fetchProfilePictureUrl(memberId);
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Error loading user data: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _fetchProfilePictureUrl(int memberId) async {
    final url = Uri.parse('https://gymsync.helioho.st/script/get_profile_picture.php?member_id=$memberId');

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);
        if (jsonResponse['success'] == true) {
          setState(() {
            _profilePicture = jsonResponse['profile_picture'];
          });
          await _saveProfilePicture(memberId.toString(), _profilePicture!);
        } else {
          print("Error fetching profile picture: ${jsonResponse['message']}");
        }
      } else {
        print("Failed to fetch image. Status Code: ${response.statusCode}");
      }
    } catch (e) {
      print("Error fetching profile picture: $e");
    }
  }

  Future<void> _uploadImageToServer() async {
    if (_image == null) return;

    SharedPreferences prefs = await SharedPreferences.getInstance();
    int memberId = prefs.getInt('member_id') ?? 0;

    final url = Uri.parse('https://gymsync.helioho.st/script/upload_profile.php');
    final request = http.MultipartRequest('POST', url);

    request.files.add(await http.MultipartFile.fromPath('profile_picture', _image!.path));
    request.fields['member_id'] = memberId.toString();

    try {
      final response = await request.send();
      final responseData = await response.stream.toBytes();
      final responseString = utf8.decode(responseData);

      if (response.statusCode == 200) {
        final jsonResponse = json.decode(responseString);
        if (jsonResponse['success'] == true) {
          setState(() {
            _profilePicture = jsonResponse['profile_picture'];
          });
          await _saveProfilePicture(memberId.toString(), _profilePicture!);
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

  Future<void> _saveProfilePicture(String memberId, String imageUrl) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('profile_picture_$memberId', imageUrl);
  }

  Future<String?> _getCachedProfilePicture(String memberId) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('profile_picture_$memberId');
  }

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
        title: const Text('User Profile'),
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
                              backgroundImage: _profilePicture != null
                                  ? NetworkImage(_profilePicture!)
                                  : const AssetImage('assets/default_profile_picture.png') as ImageProvider,
                              child: _profilePicture == null
                                  ? Icon(
                                      Icons.person,
                                      size: 80,
                                      color: Colors.blue[900],
                                    )
                                  : null,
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
                        _buildProfileDetail('Username', _username, Icons.account_circle),
                        _buildProfileDetail('Birthday', _birthday, Icons.calendar_today),
                        _buildProfileDetail('Sex', _sex, Icons.wc),
                        _buildProfileDetail('Goal', _goal, Icons.flag),  // Goal field now fixed
                        _buildProfileDetail('Initial Weight', '$_initialWeight kg', Icons.monitor_weight),
                        const SizedBox(height: 30),
                      ],
                    ),
                  ),
                ),
    );
  }
}
