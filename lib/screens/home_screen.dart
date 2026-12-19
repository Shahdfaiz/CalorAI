import 'package:calor_ai/widgets/nutrition_card.dart';
import 'package:flutter/material.dart';
import 'package:calor_ai/widgets/welcome_header.dart';
import 'package:calor_ai/theme/app_theme.dart';
import 'package:calor_ai/widgets/calories_card.dart';
import 'package:calor_ai/widgets/app_background.dart';
import 'package:calor_ai/widgets/meal_item.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:calor_ai/providers/meal_provider.dart';
import 'package:calor_ai/models/meal_model.dart';
import 'package:lottie/lottie.dart';
import 'package:go_router/go_router.dart';
import 'package:calor_ai/services/daily_goals_service.dart';
import 'package:calor_ai/services/nutrition_profile_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:calor_ai/models/nutrition_profile_model.dart';
import 'package:calor_ai/app.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final NutritionProfileService _profileService = NutritionProfileService();
  final DailyGoalsService _goalsService = DailyGoalsService();
  Map<String, double>? _dailyGoals;
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(mealProvider.notifier).loadMeals();
      _loadDailyGoals();
    });
  }

  Future<void> _loadDailyGoals() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    try {
      final NutritionProfile? profile = await _profileService.getProfile(
        user.uid,
      );
      if (profile == null || !mounted) return;
      final goals = _goalsService.calculateGoals(profile);
      setState(() {
        _dailyGoals = goals;
      });
    } catch (e) {
      debugPrint('Failed to load daily goals: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentMode = ref.watch(themeModeProvider);
    final List<Meal> meals = ref.watch(mealProvider);
    final DateTime today = DateTime.now();
    final List<Meal> todayMeals = meals.where((meal) {
      if (meal.createdAt == null) return false;
      return meal.createdAt!.year == today.year &&
          meal.createdAt!.month == today.month &&
          meal.createdAt!.day == today.day;
    }).toList();
    final double totalCalories = todayMeals.fold<double>(
      0,
      (sum, meal) => sum + meal.calories,
    );
    final double totalProtein = todayMeals.fold<double>(
      0,
      (sum, meal) => sum + meal.protein,
    );
    final double totalCarbs = todayMeals.fold<double>(
      0,
      (sum, meal) => sum + meal.carbs,
    );
    final double totalFats = todayMeals.fold<double>(
      0,
      (sum, meal) => sum + meal.fats,
    );
    final double proteinGoal = _dailyGoals?['protein'] ?? 100;
    final double carbsGoal = _dailyGoals?['carbs'] ?? 250;
    final double fatsGoal = _dailyGoals?['fats'] ?? 65;
    final double proteinProgress =
        proteinGoal > 0 ? (totalProtein / proteinGoal).clamp(0.0, 1.0) : 0;
    final double carbsProgress =
        carbsGoal > 0 ? (totalCarbs / carbsGoal).clamp(0.0, 1.0) : 0;
    final double fatsProgress =
        fatsGoal > 0 ? (totalFats / fatsGoal).clamp(0.0, 1.0) : 0;
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        title: Row(
          children: [
            Image.asset(
              'assets/images/logo.png',
              width: 30,
              height: 30,
              fit: BoxFit.contain,
            ),
            SizedBox(width: 3),
            Text(
              "CalorAI",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 23,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () {
              ref.read(themeModeProvider.notifier).state =
                  currentMode == ThemeMode.light
                      ? ThemeMode.dark
                      : ThemeMode.light;
            },
            icon: Icon(
              currentMode == ThemeMode.light
                  ? Icons.dark_mode_outlined
                  : Icons.light_mode_outlined,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
        ],
        actionsPadding: EdgeInsets.only(right: 20),
      ),
      body: AppBackground(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              WelcomeHeader(),
              SizedBox(height: 20),
              CaloriesCard(
                consumedCalories: totalCalories,
                goalCalories: (_dailyGoals?['calories'] ?? 2000).toDouble(),
              ),
              SizedBox(height: 20),
              SizedBox(
                height: 155,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    SizedBox(
                      width: 170,
                      child: NutritionCard(
                        title: "Protein",
                        value: '${totalProtein.toStringAsFixed(0)} g',
                        goal: "${proteinGoal.round()}g",
                        icon: Icons.fitness_center,
                        color: AppTheme.primaryGreen,
                        progress: proteinProgress,
                      ),
                    ),
                    SizedBox(width: 12),
                    SizedBox(
                      width: 170,
                      child: NutritionCard(
                        title: "Carbs",
                        value: "${totalCarbs.toStringAsFixed(0)} g",
                        goal: "${carbsGoal.round()}g",
                        icon: Icons.grain,
                        color: Color(0xFFD69A35),
                        progress: carbsProgress,
                      ),
                    ),
                    SizedBox(width: 12),
                    SizedBox(
                      width: 170,
                      child: NutritionCard(
                        title: "Fats",
                        value: "${totalFats.toStringAsFixed(0)} g",
                        goal: "${fatsGoal.round()}g",
                        icon: Icons.water_drop_outlined,
                        color: Color(0xFF5689C7),
                        progress: fatsProgress,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    context.go('/nutrition-plan');
                  },
                  icon: const Icon(Icons.restaurant_menu),
                  label: const Text('My Nutrition Plan'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Theme.of(context).colorScheme.primary,
                    side: BorderSide(
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                "Today's Meals",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              SizedBox(height: 8),
              if (todayMeals.isEmpty)
                Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Lottie.asset(
                        'assets/animation/Food_not_added_yet.json',
                        height: 180,
                        width: 180,
                        fit: BoxFit.contain,
                      ),
                      const Text(
                        "No meals added yet...",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.darkBrown,
                        ),
                      ),
                    ],
                  ),
                )
              else
                for (Meal meal in todayMeals)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 13),
                    child: MealItem(
                      title: meal.name,
                      desc: meal.mealType,
                      calories: meal.calories.round(),
                      icon: Icons.restaurant,
                      onDelete: () async {
                        try {
                          await ref
                              .read(mealProvider.notifier)
                              .removeMeals(meal.id);
                          if (!context.mounted) return;

                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Meal deleted successfully!'),
                            ),
                          );
                        } catch (e) {
                          if (!mounted) return;

                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Delete failed: $e')),
                          );
                        }
                      },
                    ),
                  ),
            ],
          ),
        ),
      ),
    );
  }
}
