import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/health_profile.dart'; // Ensure this path is correct
import 'dashboard_page.dart'; // Ensure this path is correct

class HealthProfileFormPage extends StatefulWidget {
  const HealthProfileFormPage({super.key});

  @override
  State<HealthProfileFormPage> createState() => _HealthProfileFormPageState();
}

class _HealthProfileFormPageState extends State<HealthProfileFormPage> {
  final _ageController = TextEditingController();
  final List<String> _selectedConditions = [];
  String _activityLevel = 'moderate';
  String _smokingStatus = 'never';
  String _occupation = 'indoor';
  bool _isPregnant = false;
  String? _selectedCondition;

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  // --- Data Persistence and Navigation Logic ---

  @override
  void initState() {
    super.initState();
    _loadSavedData();
  }

  @override
  void dispose() {
    _ageController.dispose();
    super.dispose();
  }

  Future<void> _loadSavedData() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();

    final int? savedAge = prefs.getInt('age');
    final String? savedActivityLevel = prefs.getString('activityLevel');
    final List<String>? savedConditions = prefs.getStringList('conditions');
    final String? savedSmokingStatus = prefs.getString('smokingStatus');
    final String? savedOccupation = prefs.getString('occupation');
    final bool? savedIsPregnant = prefs.getBool('isPregnant');

    setState(() {
      if (savedAge != null) {
        _ageController.text = savedAge.toString();
      }
      if (savedActivityLevel != null) {
        _activityLevel = savedActivityLevel;
      }
      if (savedConditions != null) {
        _selectedConditions.addAll(savedConditions);
      }
      if (savedSmokingStatus != null) {
        _smokingStatus = savedSmokingStatus;
      }
      if (savedOccupation != null) {
        _occupation = savedOccupation;
      }
      // Pregnancy checkbox visibility check
      final currentAge = int.tryParse(_ageController.text) ?? 0;
      if (savedIsPregnant != null && (currentAge >= 20 && currentAge <= 50)) {
        _isPregnant = savedIsPregnant;
      } else {
        // Reset if user is outside childbearing age range
        _isPregnant = false;
      }
    });
  }

  Future<void> _submitProfile() async {
    if (_formKey.currentState!.validate()) {
      final age = int.tryParse(_ageController.text) ?? 0;

      // Final age validation check (should be caught by validator but good for safety)
      if (age < 1 || age > 120) {
        return;
      }

      final SharedPreferences prefs = await SharedPreferences.getInstance();

      // Retrieve the user's name (assumed to be set on a prior sign-up/login screen)
      final String? userName = prefs.getString('userName');
      final String user = userName ?? 'User';

      final profile = HealthProfile(
        user: user,
        age: age,
        conditions: _selectedConditions,
        activityLevel: _activityLevel,
        smokingStatus: _smokingStatus,
        occupation: _occupation,
        isPregnant: _isPregnant,
      );

      // Save profile data to SharedPreferences
      await prefs.setInt('age', age);
      await prefs.setString('activityLevel', _activityLevel);
      await prefs.setStringList('conditions', _selectedConditions);
      await prefs.setString('smokingStatus', _smokingStatus);
      await prefs.setString('occupation', _occupation);
      await prefs.setBool('isPregnant', _isPregnant);

      // Mark that user has completed profile creation
      await prefs.setBool('hasCompletedProfile', true);

      // Navigate to Dashboard
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => DashboardPage(healthProfile: profile),
        ),
      );
    }
  }

  Future<void> _skipProfileCreation() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool('hasCompletedProfile', true);

    final String? userName = prefs.getString('userName');
    final String user = userName ?? 'User';

    // Create a default profile for the user
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => DashboardPage(
          healthProfile: HealthProfile(
            user: user,
            age: 30, // Default age
            conditions: const [],
            activityLevel: 'moderate',
            smokingStatus: 'never',
            occupation: 'indoor',
            isPregnant: false,
          ),
        ),
      ),
    );
  }

  // --- Condition Management Helpers ---

  void _addCondition() {
    if (_selectedCondition != null &&
        !_selectedConditions.contains(_selectedCondition)) {
      setState(() {
        _selectedConditions.add(_selectedCondition!);
        _selectedCondition = null; // Reset dropdown after selection
      });
    }
  }

  void _removeCondition(String condition) {
    setState(() {
      _selectedConditions.remove(condition);
    });
  }

  // --- UI Building Widgets ---

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: Color(0xFF2C3E50), // Darker, professional color
        ),
      ),
    );
  }

  Widget _buildDropdownField({
    required String title,
    required String currentValue,
    required List<String> options,
    required Function(String?) onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.0),
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF34495E),
            ),
          ),
        ),
        DropdownButtonFormField<String>(
          value: currentValue,
          decoration: InputDecoration(
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ),
          ),
          isExpanded: true,
          items: options.map((String value) {
            return DropdownMenuItem<String>(
              value: value,
              child: Text(_capitalizeFirstLetter(value)),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ],
    );
  }

  Widget _buildSegmentedControlField({
    required String title,
    required String currentValue,
    required List<String> options,
    required Function(String) onSelected,
  }) {
    // Only use segmented control for small number of options (like Smoking Status)
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.0),
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF34495E),
            ),
          ),
        ),
        SizedBox(
          width: double.infinity,
          child: SegmentedButton<String>(
            segments: options.map((String value) {
              return ButtonSegment<String>(
                value: value,
                label: Text(_capitalizeFirstLetter(value)),
              );
            }).toList(),
            selected: <String>{currentValue},
            onSelectionChanged: (Set<String> newSelection) {
              if (newSelection.isNotEmpty) {
                onSelected(newSelection.first);
              }
            },
            style: SegmentedButton.styleFrom(
              selectedBackgroundColor: const Color(0xFF3498DB).withOpacity(0.1),
              selectedForegroundColor: const Color(0xFF3498DB),
              side: BorderSide(color: Colors.grey.shade300),
              padding: const EdgeInsets.symmetric(horizontal: 8),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPregnancyCheckbox(int age) {
    // Only show pregnancy option if the user might be of childbearing age
    if (age < 12 || age > 55) {
      return const SizedBox();
    }

    return Padding(
      padding: const EdgeInsets.only(top: 16.0),
      child: CheckboxListTile(
        title: const Text(
          'Currently Pregnant',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Color(0xFF34495E),
          ),
        ),
        value: _isPregnant,
        onChanged: (bool? value) {
          setState(() {
            _isPregnant = value ?? false;
          });
        },
        contentPadding: EdgeInsets.zero,
        tileColor: Colors.grey.shade50,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  String _capitalizeFirstLetter(String text) {
    if (text.isEmpty) return text;
    // Special handling for acronyms/multi-word conditions
    if (text.contains(' ')) {
      return text
          .split(' ')
          .map((word) => _capitalizeFirstLetter(word))
          .join(' ');
    }
    if (text.length <= 4 && text.toUpperCase() == text)
      return text; // Keep acronyms like COPD
    return text[0].toUpperCase() + text.substring(1);
  }

  // --- BUILD METHOD ---

  @override
  Widget build(BuildContext context) {
    final age = int.tryParse(_ageController.text) ?? 0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Health Profile'),
        backgroundColor: const Color(0xFF3498DB), // Primary color for AppBar
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () {
              // ... Help dialog remains the same
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Why do we need this information?'),
                  content: const Text(
                    'Your health profile helps us provide personalized air quality recommendations. '
                    'Factors like age, health conditions, and activity level affect how air pollution impacts you. '
                    'All data is kept private and used only for risk calculation.',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('GOT IT'),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Personal Information Section
              _buildSectionHeader('Personal Details'),

              const Text(
                'Your Age',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF34495E),
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _ageController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  hintText: 'Enter your age',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  prefixIcon: const Icon(Icons.cake, color: Color(0xFF3498DB)),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
                onChanged: (_) {
                  // Re-evaluate pregnancy visibility on age change
                  setState(() {});
                },
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your age';
                  }
                  final parsedAge = int.tryParse(value);
                  if (parsedAge == null || parsedAge < 1 || parsedAge > 120) {
                    return 'Please enter a valid age (1-120)';
                  }
                  return null;
                },
              ),

              // 2. Health Conditions Section
              _buildSectionHeader('Pre-existing Conditions'),

              const Text(
                'Select any health conditions that increase your sensitivity to air quality.',
                style: TextStyle(fontSize: 14, color: Colors.grey),
              ),
              const SizedBox(height: 10),

              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _selectedCondition,
                      decoration: InputDecoration(
                        labelText: 'Select a condition to add',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 12,
                        ),
                      ),
                      items: HealthProfile.getConditionsList()
                          .where((c) => !_selectedConditions.contains(c))
                          .map((String condition) {
                            return DropdownMenuItem<String>(
                              value: condition,
                              child: Text(_capitalizeFirstLetter(condition)),
                            );
                          })
                          .toList(),
                      onChanged: (String? newValue) {
                        setState(() {
                          _selectedCondition = newValue;
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton(
                    onPressed: (_selectedCondition != null)
                        ? _addCondition
                        : null,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      backgroundColor: const Color(
                        0xFF2ECC71,
                      ), // Green for 'Add' action
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Icon(Icons.add),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Display selected conditions
              if (_selectedConditions.isNotEmpty)
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _selectedConditions.map((condition) {
                    return Chip(
                      label: Text(_capitalizeFirstLetter(condition)),
                      deleteIcon: const Icon(Icons.close, size: 16),
                      onDeleted: () => _removeCondition(condition),
                      backgroundColor: const Color(0xFFE8F5E9),
                      side: const BorderSide(color: Color(0xFF2ECC71)),
                    );
                  }).toList(),
                )
              else
                const Padding(
                  padding: EdgeInsets.only(top: 8.0),
                  child: Text(
                    'No conditions added. Tap "Select a condition" above.',
                    style: TextStyle(
                      fontStyle: FontStyle.italic,
                      color: Colors.grey,
                    ),
                  ),
                ),

              // 3. Lifestyle and Environment Section
              _buildSectionHeader('Lifestyle & Environment'),

              // Smoking Status (using Segmented Control for better UI)
              _buildSegmentedControlField(
                title: 'Smoking Status',
                currentValue: _smokingStatus,
                options: HealthProfile.getSmokingStatusOptions(),
                onSelected: (value) {
                  setState(() {
                    _smokingStatus = value;
                  });
                },
              ),
              const SizedBox(height: 16),

              // Activity Level (using Dropdown for clarity)
              _buildDropdownField(
                title: 'Typical Activity Level',
                currentValue: _activityLevel,
                options: HealthProfile.getActivityLevels(),
                onChanged: (String? value) {
                  setState(() {
                    _activityLevel = value!;
                  });
                },
              ),
              const SizedBox(height: 16),

              // Occupation (using Dropdown for clarity)
              _buildDropdownField(
                title: 'Occupation Type / Exposure',
                currentValue: _occupation,
                options: HealthProfile.getOccupationTypes(),
                onChanged: (String? value) {
                  setState(() {
                    _occupation = value!;
                  });
                },
              ),

              // Pregnancy Checkbox (Conditionally visible)
              _buildPregnancyCheckbox(age),

              const SizedBox(height: 40),

              // Submit Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _submitProfile,
                  icon: const Icon(
                    Icons.check_circle_outline,
                    color: Colors.white,
                  ),
                  label: const Text(
                    'Save Profile & Continue',
                    style: TextStyle(fontSize: 18, color: Colors.white),
                  ),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    backgroundColor: const Color(0xFF3498DB),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 5,
                  ),
                ),
              ),

              // Skip Button
              Center(
                child: TextButton(
                  onPressed: _skipProfileCreation,
                  child: const Text(
                    'Skip for now (Use Default Profile)',
                    style: TextStyle(color: Colors.grey, fontSize: 14),
                  ),
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
