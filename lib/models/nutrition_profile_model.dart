class NutritionProfile {
  final int age;
  final String gender;
  final double weight;
  final double height;
  final String activityLevel;
  final String goal;

  const NutritionProfile({
    required this.age,
    required this.weight,
    required this.height,
    required this.gender,
    required this.activityLevel,
    required this.goal,
  });
  Map<String, dynamic> toJson() {
    return {
      'age': age,
      'gender': gender,
      'weight': weight,
      'height': height,
      'activityLevel': activityLevel,
      'goal': goal,
    };
  }

  factory NutritionProfile.fromJson(Map<String, dynamic> json) {
    return NutritionProfile(
      age: (json['age'] as num).toInt(),
      weight: (json['weight'] as num).toDouble(),
      height: (json['height'] as num).toDouble(),
      gender: json['gender'] as String,
      activityLevel: json['activityLevel'] as String,
      goal: json['goal'] as String,
    );
  }
}
