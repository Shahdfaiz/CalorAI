import 'package:flutter/material.dart';
import 'package:calor_ai/services/nutrition_lookup_service.dart';
import 'package:calor_ai/models/meal_model.dart';
import 'package:calor_ai/providers/meal_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class FoodSearchScreen extends ConsumerStatefulWidget {
  const FoodSearchScreen({super.key});

  @override
  ConsumerState<FoodSearchScreen> createState() => _FoodSearchScreenState();
}

class _FoodSearchScreenState extends ConsumerState<FoodSearchScreen> {
  final NutritionLookupService _nutritionService = NutritionLookupService();

  final TextEditingController _searchController = TextEditingController();

  List<Map<String, dynamic>> _results = [];
  Map<String, dynamic>? _selectedFood;
  double _selectedWeight = 100;
  String _selectedMealType = 'Snack';
  bool _isLoading = false;
  String? _errorMessage;
  bool _isSavingMeal = false;

  Future<void> _searchFood() async {
    final query = _searchController.text.trim();

    if (query.isEmpty) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _selectedFood = null;
      _selectedWeight = 100;
    });

    try {
      final results = await _nutritionService.searchFood(query);
      print('Filtered results: ${results.length}');

      if (!mounted) return;

      setState(() {
        _results = results;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _errorMessage = 'Search failed. Please try again.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  double _calculateNutrition(String key) {
    if (_selectedFood == null) return 0;
    if (_selectedWeight <= 0) return 0;
    final value = double.tryParse(_selectedFood![key].toString()) ?? 0;
    return value * (_selectedWeight / 100);
  }

  Future<void> _addMeal() async {
    if (_selectedFood == null ||
        _selectedFood!['name'].toString().trim().isEmpty ||
        _selectedWeight <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a food and enter a valid weight.'),
        ),
      );
      return;
    }
    if (_isSavingMeal) return;
    setState(() {
      _isSavingMeal = true;
    });
    try {
      final meal = Meal(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: _selectedFood!['name'].toString(),
        description: _selectedFood!['brand']?.toString() ?? '',
        mealType: 'Snack',
        calories: _calculateNutrition('calories'),
        protein: _calculateNutrition('protein'),
        carbs: _calculateNutrition('carbs'),
        fats: _calculateNutrition('fat'),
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
    } finally {
      if (mounted) {
        setState(() {
          _isSavingMeal = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Search Food')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _searchFood(),
              decoration: InputDecoration(
                hintText: 'Search with food name...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    setState(() {
                      _results = [];
                      _selectedFood = null;
                      _selectedWeight = 100;
                      _errorMessage = null;
                    });
                  },
                ),
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _searchFood,
                child: const Text('Search'),
              ),
            ),
            const SizedBox(height: 16),
            if (_isLoading)
              const CircularProgressIndicator()
            else if (_errorMessage != null)
              Text(_errorMessage!)
            else if (_results.isEmpty)
              const Text('No foods found. Try another food name.')
            else
              Expanded(
                child: GridView.builder(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisExtent: 250,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                  ),
                  itemCount: _results.length,
                  itemBuilder: (context, index) {
                    final food = _results[index];

                    return Card(
                      child: InkWell(
                        onTap: () {
                          setState(() {
                            _selectedFood = food;
                            _selectedWeight = 100;
                          });
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                food['name']?.toString() ?? 'Unknown',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Brand: ${food['brand']}\n'
                                'Calories: ${(food['calories'] as num).toStringAsFixed(1)} kcal\n'
                                'Protein: ${food['protein']} g\n'
                                'Carbs: ${food['carbs']} g\n'
                                'Fat: ${food['fat']} g\n',
                              ),
                              const Text(
                                'Per 100 g',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            if (_selectedFood != null)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 16),
                  TextField(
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
                        _selectedWeight = double.tryParse(value) ?? 100;
                      });
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: _selectedMealType,
                    decoration: const InputDecoration(
                      labelText: 'Meal Type',
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'Breakfast',
                        child: Text('Breakfast'),
                      ),
                      DropdownMenuItem(value: 'Lunch', child: Text('Lunch')),
                      DropdownMenuItem(value: 'Dinner', child: Text('Dinner')),
                      DropdownMenuItem(value: 'Snack', child: Text('Snack')),
                    ],
                    onChanged: (value) {
                      if (value == null) return;
                      setState(() {
                        _selectedMealType = value;
                      });
                    },
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Nutrition for ${_selectedWeight.round()} g',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    'Calories: ${_calculateNutrition('calories').round()} kcal',
                  ),
                  Text(
                    'Protein: ${_calculateNutrition('protein').toStringAsFixed(1)} g',
                  ),
                  Text(
                    'Carbs: ${_calculateNutrition('carbs').toStringAsFixed(1)} g',
                  ),
                  Text(
                    'Fat: ${_calculateNutrition('fat').toStringAsFixed(1)} g',
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _isSavingMeal ? null : _addMeal,
                      icon: _isSavingMeal
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.add),
                      label: Text(_isSavingMeal ? 'Saving...' : 'Add Meal'),
                    ),
                  ),
                  const SizedBox(height: 6),
                ],
              ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}
