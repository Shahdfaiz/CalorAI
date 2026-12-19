import 'package:calor_ai/models/nutrition_profile_model.dart';

class DailyGoalsService {
  Map<String, double> calculateGoals(NutritionProfile profile) {
    double bmr;
    if (profile.gender == 'Male') {
      bmr =
          (10 * profile.weight) +
          (6.25 * profile.height) -
          (5 * profile.age) +
          5;
    } else {
      bmr =
          (10 * profile.weight) +
          (6.25 * profile.height) -
          (5 * profile.age) -
          161;
    }
    double activityMultiplier;
    switch (profile.activityLevel) {
      case 'Sedentary':
        activityMultiplier = 1.2;
        break;
      case 'Light':
        activityMultiplier = 1.375;
        break;
      case 'Moderate':
        activityMultiplier = 1.55;
        break;
      case 'Active':
        activityMultiplier = 1.725;
        break;
      case 'Very Active':
        activityMultiplier = 1.9;
        break;
      default:
        activityMultiplier = 1.55;
    }
    double calories = bmr * activityMultiplier;
    if (profile.goal == 'Lose Weight') {
      calories -= 300;
    } else if (profile.goal == 'Gain Weight') {
      calories += 300;
    }
    if (calories < 1200) {
      calories = 1200;
    }
    final double protein = profile.weight * 1.6;
    final double fats = (calories * 0.30) / 9;
    final double carbs = (calories - (protein * 4) - (fats * 9)) / 4;
    return {
      'calories': calories,
      'protein': protein,
      'carbs': carbs,
      'fats': fats,
    };
  }
}
