import 'package:flutter/material.dart';
import 'package:calor_ai/theme/app_theme.dart';
import 'package:calor_ai/models/nutrition_profile_model.dart';
import 'package:calor_ai/services/nutrition_profile_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:go_router/go_router.dart';

class NutritionProfileScreen extends StatefulWidget {
  const NutritionProfileScreen({super.key});
  @override
  State<NutritionProfileScreen> createState() => _NutritionProfileScreen();
}

class _NutritionProfileScreen extends State<NutritionProfileScreen> {
  final NutritionProfileService profileService = NutritionProfileService();
  bool isSaving = false;
  final _formKey = GlobalKey<FormState>();
  final TextEditingController ageController = TextEditingController();
  final TextEditingController weightController = TextEditingController();
  final TextEditingController heightController = TextEditingController();
  String? gender;
  String activityLevel = 'Moderate';
  String goal = 'Lose Weight';

  final List<String> activityLevels = [
    'Sedentary',
    'Light',
    'Moderate',
    'Active',
    'Very Active',
  ];
  final List<String> goals = ['Lose Weight', 'Gain Weight', 'Maintain Weight'];
  InputDecoration fieldDecoration(String label, String hint) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide(color: AppTheme.primaryGreen, width: 1.5),
      ),
    );
  }

  Widget buildTextField({
    required String label,
    required String hint,
    required TextEditingController controller,
    required String unit,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.number,
      decoration: fieldDecoration(label, hint).copyWith(suffixText: unit),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'This field is required';
        }
        final number = double.tryParse(value);
        if (number == null || number <= 0) {
          return 'Type a valid number';
        }
        return null;
      },
    );
  }

  Widget buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, top: 22),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: AppTheme.darkBrown,
        ),
      ),
    );
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Please login first.")));
      return;
    }
    setState(() {
      isSaving = true;
    });
    try {
      final profile = NutritionProfile(
        age: int.parse(ageController.text.trim()),
        gender: gender!,
        weight: double.parse(weightController.text.trim()),
        height: double.parse(heightController.text.trim()),
        activityLevel: activityLevel,
        goal: goal,
      );
      await profileService.saveProfile(userId: user.uid, profile: profile);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Nutrition profile saved successfully!")),
      );
      context.go("/home");
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not save profile: $e')));
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  Future<void> _loadProfile() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    try {
      final NutritionProfile? profile = await profileService.getProfile(
        user.uid,
      );
      if (!mounted || profile == null) return;
      setState(() {
        ageController.text = profile.age.toString();
        weightController.text = profile.weight.toString();
        heightController.text = profile.height.toString();
        gender = profile.gender;
        activityLevel = profile.activityLevel;
        goal = profile.goal;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not load profile: $e')));
    }
  }

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightBackground,
      appBar: AppBar(
        title: const Text("Nutrition Profile"),
        backgroundColor: AppTheme.lightBackground,
        foregroundColor: AppTheme.darkBrown,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Center(
                child: Icon(
                  Icons.health_and_safety_outlined,
                  size: 65,
                  color: AppTheme.primaryGreen,
                ),
              ),
              const SizedBox(height: 12),
              const Center(
                child: Text(
                  'Let’s personalize your nutrition!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.darkBrown,
                  ),
                ),
              ),
              const Center(
                child: Text(
                  'Tell us a little about yourself.',
                  style: TextStyle(color: Colors.grey, fontSize: 14),
                ),
              ),
              buildSectionTitle('Personal Information'),
              buildTextField(
                label: 'Age',
                hint: 'Enter your age',
                controller: ageController,
                unit: 'years',
              ),
              const SizedBox(height: 15),
              DropdownButtonFormField<String>(
                initialValue: gender,
                decoration: fieldDecoration('Gender', 'Select gender'),
                items: const [
                  DropdownMenuItem(value: "Male", child: Text("Male")),
                  DropdownMenuItem(value: "Female", child: Text("Female")),
                ],
                onChanged: (value) {
                  setState(() {
                    gender = value;
                  });
                },
                validator: (value) {
                  if (value == null) {
                    return 'Please select an option';
                  }
                  return null;
                },
              ),
              buildSectionTitle('Body Measurements'),
              buildTextField(
                label: 'Weight',
                hint: 'Enter your weight',
                controller: weightController,
                unit: 'kg',
              ),
              const SizedBox(height: 15),
              buildTextField(
                label: 'Height',
                hint: 'Enter your height',
                controller: heightController,
                unit: 'cm',
              ),
              buildSectionTitle("Activity Level"),
              DropdownButtonFormField(
                initialValue: activityLevel,
                decoration: fieldDecoration(
                  'Activity Level',
                  'Select activity level',
                ),
                items: activityLevels.map((level) {
                  return DropdownMenuItem(value: level, child: Text(level));
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      activityLevel = value;
                    });
                  }
                },
              ),
              buildSectionTitle("Your Goal"),
              DropdownButtonFormField(
                initialValue: goal,
                decoration: fieldDecoration(
                  'Nutrition Goal',
                  'Select your goal',
                ),
                items: goals.map((item) {
                  return DropdownMenuItem(value: item, child: Text(item));
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      goal = value;
                    });
                  }
                },
              ),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: isSaving ? null : _saveProfile,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryGreen,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  child: const Text(
                    'Create My Nutrition Plan',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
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

  @override
  void dispose() {
    ageController.dispose();
    weightController.dispose();
    heightController.dispose();
    super.dispose();
  }
}
