class NutritionPlanModel {
  final String id;
  final String userId;
  final String title;
  final String goal;
  final double dailyCalories;
  final double protein;
  final double carbs;
  final double fats;
  final List<PlannedMeal> meals;
  final DateTime createdAt;
  const NutritionPlanModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.goal,
    required this.dailyCalories,
    required this.protein,
    required this.carbs,
    required this.fats,
    required this.meals,
    required this.createdAt,
  });
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'title': title,
      'goal': goal,
      'dailyCalories': dailyCalories,
      'protein': protein,
      'carbs': carbs,
      'fats': fats,
      'meals': meals.map((meal) => meal.toJson()).toList(),
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory NutritionPlanModel.fromJson(Map<String, dynamic> json) {
    return NutritionPlanModel(
      id: json['id'] as String,
      userId: json['userId'] as String,
      title: json['title'] as String,
      goal: json['goal'] as String,
      dailyCalories: (json['dailyCalories'] as num).toDouble(),
      protein: (json['protein'] as num).toDouble(),
      carbs: (json['carbs'] as num).toDouble(),
      fats: (json['fats'] as num).toDouble(),
      meals: (json['meals'] as List<dynamic>)
          .map((meal) => PlannedMeal.fromJson(Map<String, dynamic>.from(meal)))
          .toList(),
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }
}

class PlannedMeal {
  final String name;
  final String mealType;
  final String description;
  final double calories;
  final double protein;
  final double carbs;
  final double fats;

  const PlannedMeal({
    required this.name,
    required this.mealType,
    required this.description,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fats,
  });
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'mealType': mealType,
      'description': description,
      'calories': calories,
      'protein': protein,
      'carbs': carbs,
      'fats': fats,
    };
  }

  factory PlannedMeal.fromJson(Map<String, dynamic> json) {
    return PlannedMeal(
      name: json['name'] as String,
      mealType: json['mealType'] as String,
      description: json['description'] as String,
      calories: (json['calories'] as num).toDouble(),
      protein: (json['protein'] as num).toDouble(),
      carbs: (json['carbs'] as num).toDouble(),
      fats: (json['fats'] as num).toDouble(),
    );
  }
}
