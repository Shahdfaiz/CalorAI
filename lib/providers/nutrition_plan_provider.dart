import 'package:calor_ai/models/nutrition_plan_model.dart';
import 'package:calor_ai/services/nutrition_plan_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:calor_ai/services/food_ai_service.dart';
import 'package:firebase_auth/firebase_auth.dart';

final nutritionPlanServiceProvider = Provider<NutritionPlanService>((ref) {
  return NutritionPlanService();
});
final nutritionPlanProvider = StateNotifierProvider<NutritionPlanNotifier,
    AsyncValue<NutritionPlanModel?>>((ref) {
  return NutritionPlanNotifier(ref.read(nutritionPlanServiceProvider));
});

class NutritionPlanNotifier
    extends StateNotifier<AsyncValue<NutritionPlanModel?>> {
  final NutritionPlanService nutritionPlanService;
  NutritionPlanNotifier(this.nutritionPlanService)
      : super(const AsyncValue.data(null));
  Future<void> loadPlan() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      state = const AsyncValue.data(null);
      return;
    }
    state = const AsyncValue.loading();
    try {
      final plan = await nutritionPlanService.getLatestPlan(user.uid);
      state = AsyncValue.data(plan);
    } catch (e, stackTrace) {
      state = AsyncValue.error(e, stackTrace);
    }
  }

  Future<NutritionPlanModel> generatePlan({
    required Map<String, dynamic> userProfile,
    required Map<String, double> dailyGoals,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw Exception('User is not logged in.');
    }

    try {
      final aiService = FoodAIService();
      final result = await aiService.generateNutritionPlan(
        userProfile: userProfile,
        dailyGoals: dailyGoals,
      );
      if (result['meals'] is! List) {
        throw Exception('Invalid meals data returned by AI.');
      }
      final mealsData = result['meals'] as List<dynamic>;
      final List<PlannedMeal> meals = [];
      for (final item in mealsData) {
        final meal = Map<String, dynamic>.from(item as Map);
        meals.add(
          PlannedMeal(
            name: meal['name'].toString(),
            mealType: meal['mealType'].toString(),
            description: meal['description'].toString(),
            calories: (meal['calories'] as num).toDouble(),
            protein: (meal['protein'] as num).toDouble(),
            carbs: (meal['carbs'] as num).toDouble(),
            fats: (meal['fats'] as num).toDouble(),
          ),
        );
      }
      final plan = NutritionPlanModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        userId: user.uid,
        title: result['title'].toString(),
        goal: result['goal'].toString(),
        dailyCalories: (result['dailyCalories'] as num).toDouble(),
        protein: (result['protein'] as num).toDouble(),
        carbs: (result['carbs'] as num).toDouble(),
        fats: (result['fats'] as num).toDouble(),
        meals: meals,
        createdAt: DateTime.now(),
      );
      return plan;
    } catch (e) {
      rethrow;
    }
  }

  Future<void> savePlan(NutritionPlanModel plan) async {
    state = AsyncValue.loading();
    try {
      await nutritionPlanService.savePlan(plan: plan);
      state = AsyncValue.data(plan);
    } catch (e, stackTrace) {
      state = AsyncValue.error(e, stackTrace);
      rethrow;
    }
  }

  Future<void> deletePlan(String planId) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    try {
      await nutritionPlanService.deletePlan(userId: user.uid, planId: planId);
      state = const AsyncValue.data(null);
    } catch (e, stackTrace) {
      state = AsyncValue.error(e, stackTrace);
      rethrow;
    }
  }
}
