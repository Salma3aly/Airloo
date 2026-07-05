import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../models/health_profile.dart';
import 'edit_profile_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  File? _profileImage;
  Map<String, dynamic> _userData = {};
  HealthProfile? _healthProfile;
  bool _isLoading = true;
  final ImagePicker _imagePicker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _loadUserData();
    _loadProfileImage();
  }

  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();

    // Personal info
    final userName = prefs.getString('userName');
    final email = prefs.getString('userEmail');

    // Health info
    final age = prefs.getInt('age');
    final activityLevel = prefs.getString('activityLevel');
    final conditions = prefs.getStringList('conditions');
    final smokingStatus = prefs.getString('smokingStatus');
    final occupation = prefs.getString('occupation');
    final isPregnant = prefs.getBool('isPregnant');

    setState(() {
      _userData = {
        'userName': userName,
        'email': email,
        'age': age,
        'activityLevel': activityLevel,
        'conditions': conditions,
        'smokingStatus': smokingStatus,
        'occupation': occupation,
        'isPregnant': isPregnant,
      };

      if (age != null && activityLevel != null) {
        _healthProfile = HealthProfile(
          user: userName ?? 'User',
          age: age,
          conditions: conditions ?? [],
          activityLevel: activityLevel,
          smokingStatus: smokingStatus ?? 'never',
          occupation: occupation ?? 'indoor',
          isPregnant: isPregnant ?? false,
        );
      }

      _isLoading = false;
    });
  }

  Future<void> _loadProfileImage() async {
    final prefs = await SharedPreferences.getInstance();
    final imagePath = prefs.getString('profileImagePath');
    if (imagePath != null) {
      setState(() {
        _profileImage = File(imagePath);
      });
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    final pickedFile = await _imagePicker.pickImage(source: source);
    if (pickedFile != null) {
      setState(() {
        _profileImage = File(pickedFile.path);
      });
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('profileImagePath', pickedFile.path);
    }
  }

  void _showImagePickerDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Choose Image Source'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Camera'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Gallery'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHealthRiskIndicator() {
    if (_healthProfile == null) return const SizedBox();

    final riskIndex = _healthProfile!.calculateHealthRiskIndex(3);
    String riskLevel;
    Color riskColor;

    if (riskIndex <= 30) {
      riskLevel = 'Low Risk';
      riskColor = Colors.green;
    } else if (riskIndex <= 60) {
      riskLevel = 'Medium Risk';
      riskColor = Colors.orange;
    } else {
      riskLevel = 'High Risk';
      riskColor = Colors.red;
    }

    return Card(
      elevation: 3,
      margin: const EdgeInsets.symmetric(vertical: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Health Risk Assessment',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: riskIndex / 100,
              backgroundColor: Colors.grey[200],
              valueColor: AlwaysStoppedAnimation<Color>(riskColor),
              minHeight: 12,
              borderRadius: BorderRadius.circular(6),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  riskLevel,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: riskColor,
                  ),
                ),
                Text(
                  '$riskIndex%',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: riskColor,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () async {
              final updatedData = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => EditProfilePage(initialData: _userData),
                ),
              );
              if (updatedData != null) {
                _loadUserData();
              }
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            GestureDetector(
              onTap: _showImagePickerDialog,
              child: CircleAvatar(
                radius: 60,
                backgroundImage: _profileImage != null
                    ? FileImage(_profileImage!)
                    : null,
                child: _profileImage == null
                    ? const Icon(Icons.person, size: 60, color: Colors.grey)
                    : null,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              _healthProfile?.user ?? 'User',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            Text(
              _userData['email'] ?? 'No email provided',
              style: TextStyle(fontSize: 16, color: Colors.grey[600]),
            ),
            const SizedBox(height: 24),
            _buildHealthRiskIndicator(),
            const SizedBox(height: 24),
            ..._userData.entries.map((entry) {
              final key = entry.key;
              final value = entry.value;
              if (value == null || value.toString().isEmpty || key == 'userName' || key == 'email') {
                return const SizedBox();
              }
              return ListTile(
                title: Text(
                  key,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(value.toString()),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }
}