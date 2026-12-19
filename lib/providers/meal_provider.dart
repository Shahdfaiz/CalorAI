import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:calor_ai/models/meal_model.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:calor_ai/services/meal_service.dart';

class MealNotifier extends StateNotifier<List<Meal>> {
  MealNotifier() : super([]);
  final MealService mealService = MealService();

  Future<void> loadMeals() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      state = [];
      return;
    }
    state = await mealService.getMeals(user.uid);
  }

  Future<void> addMeal(Meal meal) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw Exception("User isn't logged in.");
    }
    await mealService.addMeal(userId: user.uid, meal: meal);
    List<Meal> updatedMeals = [];
    for (Meal oldMeal in state) {
      updatedMeals.add(oldMeal);
    }
    updatedMeals.add(meal);
    state = updatedMeals;
  }

  Future<void> removeMeals(String mealId) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw Exception("User isn't logged in.");
    }
    await mealService.deleteMeal(userId: user.uid, mealId: mealId);
    List<Meal> updatedMeals = [];
    for (Meal meal in state) {
      if (meal.id != mealId) {
        updatedMeals.add(meal);
      }
    }
    state = updatedMeals;
  }

  double calculateCalories() {
    double totalCalories = 0;
    for (Meal meal in state) {
      totalCalories = totalCalories + meal.calories;
    }
    return totalCalories;
  }

  double calculateProtein() {
    double totalProtein = 0;
    for (Meal meal in state) {
      totalProtein = totalProtein + meal.protein;
    }
    return totalProtein;
  }

  double calculateCarbs() {
    double totalCarbs = 0;
    for (Meal meal in state) {
      totalCarbs = totalCarbs + meal.carbs;
    }
    return totalCarbs;
  }

  double calculateFats() {
    double totalFats = 0;
    for (Meal meal in state) {
      totalFats = totalFats + meal.fats;
    }
    return totalFats;
  }
}

final mealProvider = StateNotifierProvider<MealNotifier, List<Meal>>((ref) {
  return MealNotifier();
});
