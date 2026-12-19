import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:calor_ai/providers/nutrition_plan_provider.dart';
import 'package:calor_ai/models/nutrition_plan_model.dart';
import 'package:lottie/lottie.dart';
import 'package:go_router/go_router.dart';
import 'package:calor_ai/services/nutrition_profile_service.dart';
import 'package:calor_ai/services/daily_goals_service.dart';
import 'package:firebase_auth/firebase_auth.dart';

class NutritionPlanScreen extends ConsumerStatefulWidget {
  const NutritionPlanScreen({super.key});
  @override
  ConsumerState<NutritionPlanScreen> createState() =>
      _NutritionPlanScreenState();
}

class _NutritionPlanScreenState extends ConsumerState<NutritionPlanScreen> {
  NutritionPlanModel? _draftPlan;
  bool _isGenerating = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(nutritionPlanProvider.notifier).loadPlan();
    });
  }

  Future<void> _generatePlan() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    setState(() {
      _isGenerating = true;
      _draftPlan = null;
    });
    try {
      final profileService = NutritionProfileService();
      final goalsService = DailyGoalsService();
      final profile = await profileService.getProfile(user.uid);
      if (profile == null) {
        throw Exception('Please complete your nutrition profile first.');
      }
      final userProfile = {
        'age': profile.age,
        'gender': profile.gender,
        'weight': profile.weight,
        'height': profile.height,
        'activityLevel': profile.activityLevel,
        'goal': profile.goal,
      };
      final dailyGoals = goalsService.calculateGoals(profile);
      final draft = await ref
          .read(nutritionPlanProvider.notifier)
          .generatePlan(userProfile: userProfile, dailyGoals: dailyGoals);
      if (!mounted) return;
      setState(() {
        _draftPlan = draft;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Plan generation failed: $e')));
    } finally {
      if (mounted) {
        setState(() {
          _isGenerating = false;
        });
      }
    }
  }

  Future<void> _acceptPlan() async {
    final draft = _draftPlan;
    if (draft == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('No draft plan available!')));
      return;
    }

    if (_isSaving) return;
    setState(() {
      _isSaving = true;
    });
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Saving plan...')));
    try {
      await ref.read(nutritionPlanProvider.notifier).savePlan(draft);
      debugPrint('Nutrition plan saved successfully');
      if (!mounted) return;
      setState(() {
        _draftPlan = null;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nutrition plan saved successfully!')),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Save failed: $e')));
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  void _discardDraft() {
    setState(() {
      _draftPlan = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final planState = ref.watch(nutritionPlanProvider);
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        foregroundColor: Theme.of(context).colorScheme.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: const Text('Nutrition Plan'),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            context.pop();
          },
        ),
      ),
      body: planState.when(
        data: (NutritionPlanModel? plan) {
          final displayedPlan = _draftPlan ?? plan;
          if (displayedPlan == null) {
            return Center(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Lottie.asset(
                      'assets/animation/No_plan_yet.json',
                      height: 220,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No Nutrition Plan Yet!',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Your personalized nutrition plan will appear here.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 15,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      onPressed: _isGenerating ? null : _generatePlan,
                      icon: _isGenerating
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.auto_awesome),
                      label: Text(
                        _isGenerating
                            ? 'Generating Plan...'
                            : 'Generate My Nutrition Plan',
                      ),
                    ),
                  ],
                ),
              ),
            );
          }
          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  displayedPlan.title,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Goal:${displayedPlan.goal}',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 24),
                _buildNutritionCard(
                  context,
                  'Daily Calories',
                  '${displayedPlan.dailyCalories.toStringAsFixed(0)} kcal',
                  Icons.local_fire_department,
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 2,
                      child: _buildNutritionCard(
                        context,
                        'Protein',
                        '${displayedPlan.protein.toStringAsFixed(1)} g',
                        Icons.fitness_center,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Expanded(
                      flex: 2,
                      child: _buildNutritionCard(
                        context,
                        'Fats',
                        '${displayedPlan.fats.toStringAsFixed(1)} g',
                        Icons.water_drop,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _buildNutritionCard(
                  context,
                  'Carbohydrates',
                  '${displayedPlan.carbs.toStringAsFixed(1)} g',
                  Icons.grain,
                ),
                const SizedBox(height: 28),
                Text(
                  'Your Planned Meals',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 12),
                if (displayedPlan.meals.isEmpty)
                  const Text('No meals added to this plan yet.'),
                for (final meal in displayedPlan.meals)
                  _buildPlannedMealCard(context, meal),
                if (_draftPlan == null && plan != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 20),
                    child: SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: _isGenerating ? null : _generatePlan,
                        icon: const Icon(Icons.refresh),
                        label: Text(
                          _isGenerating ? 'Generating...' : 'Generate New Plan',
                        ),
                      ),
                    ),
                  ),
                if (_draftPlan != null)
                  Column(
                    children: [
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: _isSaving ? null : _acceptPlan,
                          icon: const Icon(Icons.check),
                          label: Text(
                            _isSaving ? 'Saving...' : 'Accept & Save Plan',
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton(
                          onPressed: _isSaving ? null : _discardDraft,
                          child: const Text('Discard Plan'),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          );
        },
        error: (error, stackTrace) {
          return Center(child: Text('Could not load plan: $error'));
        },
        loading: () {
          return const Center(child: CircularProgressIndicator());
        },
      ),
    );
  }
}

Widget _buildNutritionCard(
  BuildContext context,
  String title,
  String value,
  IconData icon,
) {
  return Card(
    color: Theme.of(context).cardColor,
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                size: 25,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

Widget _buildPlannedMealCard(BuildContext context, PlannedMeal meal) {
  return Card(
    color: Theme.of(context).cardColor,
    margin: const EdgeInsets.only(bottom: 10),
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            meal.name,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            meal.mealType,
            style: TextStyle(color: Theme.of(context).colorScheme.primary),
          ),
          const SizedBox(height: 8),
          Text(
            meal.description,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${meal.calories.toStringAsFixed(0)} kcal',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
        ],
      ),
    ),
  );
}
