import 'dart:convert';
import 'dart:io'; // For file handling
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart'; // For image picking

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
  double _currentWeight = 0;
  bool _isLoading = true;
  File? _image;
  String? _profilePictureUrl; // Store the profile picture URL

  List<FlSpot> weightData = [];
  List<FlSpot> workoutsData = [];

  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      setState(() {
        _username = prefs.getString('username') ?? '';
        _birthday = prefs.getString('birthday') ?? '';
        _sex = prefs.getString('sex') ?? '';
        _goal = prefs.getString('goal') ?? '';
        _initialWeight = double.tryParse(prefs.getString('weight') ?? '0') ?? 0;
        _currentWeight = _initialWeight;
        _profilePictureUrl = prefs.getString('https://i.ibb.co/vhMZFcv/alya.jpg'); // Fetch the profile picture URL from SharedPreferences
      });

      await _fetchUserProgress();
      setState(() {
        _isLoading = false;
      });
    } catch (e) {
      print("Error loading user data: $e");
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _fetchUserProgress() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    int memberId = prefs.getInt('member_id') ?? 0;

    final response = await http.get(
      Uri.parse('https://gymsync.helioho.st/script/get_user_progress.php?member_id=$memberId'),
    );

    if (response.statusCode == 200) {
      final progressData = jsonDecode(response.body);
      if (progressData['success'] == true) {
        weightData.clear();
        workoutsData.clear();

        for (var entry in progressData['data']) {
          DateTime workoutDate = DateTime.parse(entry['workout_date']);
          double weight = (entry['weight'] as num).toDouble();
          double workoutsPerDay = (entry['workouts_per_day'] as num).toDouble();

          weightData.add(FlSpot(workoutDate.millisecondsSinceEpoch.toDouble(), weight));
          workoutsData.add(FlSpot(workoutDate.millisecondsSinceEpoch.toDouble(), workoutsPerDay));
        }

        setState(() {});
      } else {
        print('Error fetching progress: ${progressData['message']}');
      }
    } else {
      print('Failed to fetch progress: ${response.statusCode}');
    }
  }

  Future<void> _pickImage() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _image = File(pickedFile.path);
      });
      // Upload the image to ImgBB
      await _uploadImageToImgBB();
    }
  }

  Future<void> _uploadImageToImgBB() async {
    if (_image == null) return;

    final url = Uri.parse("https://api.imgbb.com/1/upload");
    final request = http.MultipartRequest("POST", url);

    request.files.add(await http.MultipartFile.fromPath('image', _image!.path));
    request.fields['key'] = 'b4ed67ebad6f27378122322cb281bbaf'; // Your ImgBB API key

    try {
      final response = await request.send();

      if (response.statusCode == 200) {
        final responseData = await response.stream.toBytes();
        final jsonResponse = json.decode(utf8.decode(responseData));
        setState(() {
          _profilePictureUrl = jsonResponse['data']['url']; // Get the image URL
        });
        _saveProfilePictureUrl(_profilePictureUrl!);
      } else {
        print("Failed to upload image: ${response.statusCode}");
      }
    } catch (e) {
      print("Error uploading image: $e");
    }
  }

  Future<void> _saveProfilePictureUrl(String imageUrl) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    int memberId = prefs.getInt('member_id') ?? 0;

    final response = await http.post(
      Uri.parse('https://gymsync.helioho.st/script/update_profile_picture.php'),
      body: {
        'member_id': memberId.toString(),
        'profile_picture_url': imageUrl,
      },
    );

    if (response.statusCode == 200) {
      print('Profile picture updated successfully');
    } else {
      print('Failed to update profile picture');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('User Profile'),
        backgroundColor: const Color(0xFF42A5F5),
      ),
      body: Center(
        child: _isLoading
            ? const CircularProgressIndicator()
            : SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      GestureDetector(
                        onTap: _pickImage,
                        child: CircleAvatar(
                          radius: 80,
                          backgroundColor: Colors.white,
                          child: _profilePictureUrl == null
                              ? Icon(
                                  Icons.person,
                                  size: 80,
                                  color: Colors.blue[900],
                                )
                              : ClipOval(
                                  child: Image.network(
                                    _profilePictureUrl!,
                                    fit: BoxFit.cover,
                                    width: 160,
                                    height: 160,
                                    loadingBuilder: (context, child, loadingProgress) {
                                      if (loadingProgress == null) {
                                        return child;
                                      } else {
                                        return Center(
                                          child: CircularProgressIndicator(
                                            value: loadingProgress.expectedTotalBytes != null
                                                ? loadingProgress.cumulativeBytesLoaded /
                                                    (loadingProgress.expectedTotalBytes ?? 1)
                                                : null,
                                          ),
                                        );
                                      }
                                    },
                                  ),
                                ),
                        ),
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
                      Card(
                        elevation: 5,
                        shadowColor: Colors.black.withOpacity(0.1),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildProfileDetail('Username', _username),
                              _buildProfileDetail('Birthday', _birthday),
                              _buildProfileDetail('Sex', _sex),
                              _buildProfileDetail('Goal', _goal),
                              _buildProfileDetail('Initial Weight', '$_initialWeight kg'),
                              _buildProfileDetail('Current Weight', '$_currentWeight kg'),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 30),
                      _buildWeightLineChart(),
                      const SizedBox(height: 30),
                      _buildWorkoutBarChart(),
                    ],
                  ),
                ),
              ),
      ),
    );
  }

  Widget _buildProfileDetail(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: Colors.blueGrey),
          ),
          Text(
            value,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w400),
          ),
        ],
      ),
    );
  }

  Widget _buildWeightLineChart() {
    return Container(
      height: 220,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.3),
            spreadRadius: 2,
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: LineChart(
        LineChartData(
          lineBarsData: [
            LineChartBarData(
              spots: weightData,
              isCurved: true,
              color: Colors.green,
              barWidth: 4,
              belowBarData: BarAreaData(show: true, color: Colors.green.withOpacity(0.3)),
            ),
          ],
          titlesData: FlTitlesData(show: false),
          borderData: FlBorderData(show: false),
          lineTouchData: LineTouchData(
            touchTooltipData: LineTouchTooltipData(
              getTooltipItems: (touchedSpots) {
                return touchedSpots.map((spot) {
                  DateTime date = DateTime.fromMillisecondsSinceEpoch(spot.x.toInt());
                  return LineTooltipItem(
                    '${DateFormat.yMMMMd().format(date)}\nWeight: ${spot.y}',
                    const TextStyle(color: Colors.white),
                  );
                }).toList();
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildWorkoutBarChart() {
    return Container(
      height: 300,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.3),
            spreadRadius: 2,
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SizedBox(
          width: workoutsData.length * 20.0,
          child: BarChart(
            BarChartData(
              barTouchData: BarTouchData(
                touchTooltipData: BarTouchTooltipData(
                  getTooltipItem: (group, groupIndex, rod, rodIndex) {
                    DateTime date = DateTime.fromMillisecondsSinceEpoch(group.x.toInt());
                    return BarTooltipItem(
                      '${DateFormat.yMMMMd().format(date)}\nWorkouts: ${rod.toY}',
                      const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    );
                  },
                  tooltipPadding: const EdgeInsets.all(10),
                  tooltipMargin: 5,
                ),
              ),
              barGroups: workoutsData.map((FlSpot spot) {
                return BarChartGroupData(
                  x: spot.x.toInt(),
                  barRods: [
                    BarChartRodData(
                      toY: spot.y,
                      gradient: LinearGradient(
                        colors: [
                          Colors.blue.withOpacity(0.5),
                          Colors.blue,
                        ],
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                      ),
                      width: 12,
                    ),
                  ],
                );
              }).toList(),
              titlesData: FlTitlesData(show: false),
              borderData: FlBorderData(show: false),
              gridData: FlGridData(show: true),
              maxY: 15.0,
            ),
          ),
        ),
      ),
    );
  }
}
