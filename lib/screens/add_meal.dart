import 'package:flutter/material.dart';
import 'package:calor_ai/theme/app_theme.dart';
import 'package:go_router/go_router.dart';
// import 'dart:io';
import 'dart:typed_data';
import 'package:image_picker/image_picker.dart';
import 'package:calor_ai/services/food_ai_service.dart';
import 'package:calor_ai/providers/meal_provider.dart';
import 'package:calor_ai/models/meal_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AddMeal extends ConsumerStatefulWidget {
  const AddMeal({super.key});
  @override
  ConsumerState<AddMeal> createState() => _AddMeal();
}

class _AddMeal extends ConsumerState<AddMeal> {
  final ImagePicker _picker = ImagePicker();
  // File? _selectedImage;
  Uint8List? _selectedImageBytes;
  final FoodAIService _foodAIService = FoodAIService();
  bool _isAnalyzing = false;
  Map<String, dynamic>? _analysisResult;
  String _selectedMealType = 'Breakfast';
  double _portionGrams = 0;
  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: source,
        imageQuality: 85,
      );
      if (image != null) {
        // _selectedImage = File(image.path);
        final Uint8List imageBytes = await image.readAsBytes();
        setState(() {
          _selectedImageBytes = imageBytes;
        });
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not select image: $e')));
    }
  }

  Future<void> _analyzedMeal() async {
    if (_selectedImageBytes == null) return;
    setState(() {
      _isAnalyzing = true;
      _analysisResult = null;
    });
    try {
      final result = await _foodAIService.analyzeFood(_selectedImageBytes!);
      if (!mounted) return;
      setState(() {
        _analysisResult = result;
        _portionGrams = double.tryParse(result['portionGrams'].toString()) ?? 0;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) {
        setState(() {
          _isAnalyzing = false;
        });
      }
    }
  }

  double _adjustedValue(String key) {
    if (_analysisResult == null) return 0;
    final originalGrams =
        double.tryParse(_analysisResult!['portionGrams'].toString()) ?? 0;
    final originalValue =
        double.tryParse(_analysisResult![key].toString()) ?? 0;
    if (originalGrams <= 0 || _portionGrams <= 0) {
      return 0;
    }
    return originalValue * (_portionGrams / originalGrams);
  }

  Future<void> _saveMeal() async {
    if (_analysisResult == null) return;
    try {
      final meal = Meal(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: _analysisResult!['foodName'].toString(),
        description: (_analysisResult!['ingredients'] as List).join(', '),
        mealType: _selectedMealType,
        calories: _adjustedValue('calories'),
        protein: _adjustedValue('protein'),
        carbs: _adjustedValue('carbs'),
        fats: _adjustedValue('fat'),
        createdAt: DateTime.now(),
      );
      await ref.read(mealProvider.notifier).addMeal(meal);
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Meal saved successfully!')));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Save failed: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text("Add Your Meal"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_outlined),
          onPressed: () => context.go('/home'),
        ),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        foregroundColor: Theme.of(context).colorScheme.onSurface,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 20),
            Text(
              "What are you eating today?",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              "Take a photo of your meal and your AI assistant will help you estimate its nutrition.",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 30),
            Container(
              width: double.infinity,
              height: 250,
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: AppTheme.primaryGreen.withValues(alpha: 0.3),
                  width: 1.5,
                ),
              ),
              child: _selectedImageBytes == null
                  ? Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.add_a_photo_outlined,
                          size: 65,
                          color: AppTheme.primaryGreen,
                        ),
                        SizedBox(height: 10),
                        Text(
                          'Your meal photo will appear here',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.onSurface,
                            fontSize: 15,
                          ),
                        ),
                      ],
                    )
                  : ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: Image.memory(
                        _selectedImageBytes!,
                        width: double.infinity,
                        height: 250,
                        fit: BoxFit.contain,
                      ),
                    ),
            ),
            const SizedBox(height: 25),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton.icon(
                onPressed: () => _pickImage(ImageSource.camera),
                icon: const Icon(Icons.camera_alt_outlined),
                label: const Text("Take a photo"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryGreen,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 15),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: OutlinedButton.icon(
                onPressed: () {
                  _pickImage(ImageSource.gallery);
                },
                icon: const Icon(Icons.photo_library_outlined),
                label: const Text("Choose from Gallery"),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.primaryGreen,
                  side: const BorderSide(color: AppTheme.primaryGreen),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton.icon(
                onPressed: _selectedImageBytes == null || _isAnalyzing
                    ? null
                    : _analyzedMeal,
                icon: _isAnalyzing
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.auto_awesome),
                label: Text(_isAnalyzing ? 'Analyzing...' : 'Analyze My Meal'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryGreen,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadiusGeometry.circular(15),
                  ),
                ),
              ),
            ),
            if (_analysisResult != null)
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(top: 20),
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'AI Food Analysis',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryGreen,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Food: ${_analysisResult!['foodName']}\n'
                      'Calories: ${_adjustedValue('calories').round()} kcal\n'
                      'Protein: ${_adjustedValue('protein').toStringAsFixed(1)} g\n'
                      'Carbohydrates: ${_adjustedValue('carbs').toStringAsFixed(1)} g\n'
                      'Fats: ${_adjustedValue('fat').toStringAsFixed(1)} g\n',
                      style: TextStyle(
                        fontSize: 16,
                        height: 1.8,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      initialValue: _portionGrams.toStringAsFixed(0),
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Portion Weight (grams)',
                        border: OutlineInputBorder(),
                        suffixText: 'g',
                      ),
                      onChanged: (value) {
                        setState(() {
                          _portionGrams = double.tryParse(value) ?? 0;
                        });
                      },
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Main Ingredients',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryGreen,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      (_analysisResult!['ingredients'] as List).join(', '),
                      style: TextStyle(
                        fontSize: 16,
                        height: 1.8,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Meal Type',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryGreen,
                      ),
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      dropdownColor: Theme.of(context).cardColor,
                      initialValue: _selectedMealType,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurface,
                        fontSize: 16,
                      ),
                      decoration: InputDecoration(
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide(
                            color: AppTheme.primaryGreen,
                            width: 1.5,
                          ),
                        ),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'Breakfast',
                          child: Text("Breakfast"),
                        ),
                        DropdownMenuItem(value: 'Lunch', child: Text("Lunch")),
                        DropdownMenuItem(
                          value: 'Dinner',
                          child: Text("Dinner"),
                        ),
                        DropdownMenuItem(value: 'Snack', child: Text("Snack")),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setState(() {
                            _selectedMealType = value;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton.icon(
                        onPressed: _analysisResult == null ? null : _saveMeal,
                        icon: const Icon(Icons.save),
                        label: const Text('Confirm & Save'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primaryGreen,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
