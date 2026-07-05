import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';


class EditProfilePage extends StatefulWidget {
  final Map<String, dynamic> initialData;

  const EditProfilePage({super.key, required this.initialData});

  @override
  _EditProfilePageState createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _ageController;
  late String _activityLevel;
  late String _smokingStatus;
  late String _occupation;
  late bool _isPregnant;
  late List<String> _conditions;
  String? _selectedCondition;

  final List<String> allConditions = ['allergies', 'diabetes', 'hypertension', 'asthma'];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialData['userName'] ?? '');
    _emailController = TextEditingController(text: widget.initialData['email'] ?? '');
    _ageController = TextEditingController(text: widget.initialData['age']?.toString() ?? '');
    _activityLevel = widget.initialData['activityLevel'] ?? 'moderate';
    _smokingStatus = widget.initialData['smokingStatus'] ?? 'never';
    _occupation = widget.initialData['occupation'] ?? 'indoor';
    _isPregnant = widget.initialData['isPregnant'] ?? false;
    _conditions = List<String>.from(widget.initialData['conditions'] ?? []);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _ageController.dispose();
    super.dispose();
  }

  Future<void> _saveData() async {
    if (_formKey.currentState!.validate()) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('userName', _nameController.text);
      await prefs.setString('userEmail', _emailController.text);
      await prefs.setInt('age', int.tryParse(_ageController.text) ?? 0);
      await prefs.setString('activityLevel', _activityLevel);
      await prefs.setString('smokingStatus', _smokingStatus);
      await prefs.setString('occupation', _occupation);
      await prefs.setBool('isPregnant', _isPregnant);
      await prefs.setStringList('conditions', _conditions);

      Navigator.pop(context, true);
    }
  }

  String _capitalizeFirstLetter(String text) {
    if (text.isEmpty) return '';
    return text[0].toUpperCase() + text.substring(1);
  }

  void _addCondition() {
    if (_selectedCondition != null && !_conditions.contains(_selectedCondition)) {
      setState(() {
        _conditions.add(_selectedCondition!);
        _selectedCondition = null;
      });
    }
  }

  void _removeCondition(String condition) {
    setState(() {
      _conditions.remove(condition);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Profile'),
        actions: [
          TextButton(
            onPressed: _saveData,
            child: const Text(
              'Save',
              style: TextStyle(
                color: Colors.blue,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Full Name'),
              ),
              TextFormField(
                controller: _emailController,
                decoration: const InputDecoration(labelText: 'Email'),
                keyboardType: TextInputType.emailAddress,
              ),
              TextFormField(
                controller: _ageController,
                decoration: const InputDecoration(labelText: 'Age'),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your age';
                  }
                  final age = int.tryParse(value);
                  if (age == null || age < 1 || age > 120) {
                    return 'Please enter a valid age (1-120)';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              
              const Text(
                'Health Information',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF2C3E50)),
              ),
              const SizedBox(height: 16),
              const Text('Pre-existing Conditions', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              const Text(
                'Select any health conditions that may affect your sensitivity to air quality',
                style: TextStyle(fontSize: 14, color: Colors.grey),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _selectedCondition,
                      decoration: const InputDecoration(
                        labelText: 'Select a condition',
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                      ),
                      items: allConditions.map((String condition) {
                        return DropdownMenuItem<String>(
                          value: condition,
                          child: Text(_capitalizeFirstLetter(condition)),
                        );
                      }).toList(),
                      onChanged: (String? newValue) {
                        setState(() {
                          _selectedCondition = newValue;
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton(
                    onPressed: _addCondition,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                    ),
                    child: const Text('Add'),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              if (_conditions.isNotEmpty) ...[
                const Text('Selected Conditions:', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _conditions.map((condition) {
                    return Chip(
                      label: Text(_capitalizeFirstLetter(condition)),
                      deleteIcon: const Icon(Icons.close, size: 16),
                      onDeleted: () => _removeCondition(condition),
                      backgroundColor: const Color(0xFFE8F5E9),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),
              ],
              
              const Text(
                'Lifestyle Information',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF2C3E50)),
              ),
              const SizedBox(height: 16),
              
              const Text('Activity Level', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              DropdownButtonFormField<String>(
                value: _activityLevel,
                decoration: const InputDecoration(labelText: 'Activity Level'),
                items: ['low', 'moderate', 'athlete'].map((String value) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text(_capitalizeFirstLetter(value)),
                  );
                }).toList(),
                onChanged: (String? newValue) {
                  setState(() {
                    _activityLevel = newValue!;
                  });
                },
              ),
              const SizedBox(height: 16),
              
              const Text('Smoking Status', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              DropdownButtonFormField<String>(
                value: _smokingStatus,
                decoration: const InputDecoration(labelText: 'Smoking Status'),
                items: ['never', 'former', 'current'].map((String value) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text(_capitalizeFirstLetter(value)),
                  );
                }).toList(),
                onChanged: (String? newValue) {
                  setState(() {
                    _smokingStatus = newValue!;
                  });
                },
              ),
              const SizedBox(height: 16),
              
              const Text('Occupation Type', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              DropdownButtonFormField<String>(
                value: _occupation,
                decoration: const InputDecoration(labelText: 'Occupation'),
                items: ['indoor', 'outdoor', 'physical'].map((String value) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text(_capitalizeFirstLetter(value)),
                  );
                }).toList(),
                onChanged: (String? newValue) {
                  setState(() {
                    _occupation = newValue!;
                  });
                },
              ),
              const SizedBox(height: 16),
              
              if ((int.tryParse(_ageController.text) ?? 0) >= 20 && (int.tryParse(_ageController.text) ?? 0) <= 50)
                CheckboxListTile(
                  title: const Text('Pregnant'),
                  value: _isPregnant,
                  onChanged: (bool? value) {
                    setState(() {
                      _isPregnant = value ?? false;
                    });
                  },
                  contentPadding: EdgeInsets.zero,
                ),
            ],
          ),
        ),
      ),
    );
  }
}