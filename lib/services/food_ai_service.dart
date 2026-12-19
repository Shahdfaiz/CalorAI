import 'dart:typed_data';
import 'package:firebase_ai/firebase_ai.dart';
import 'dart:convert';

class FoodAIService {
  final GenerativeModel _model = FirebaseAI.googleAI().generativeModel(
    model: 'gemini-3.5-flash-lite',
  );

  Future<Map<String, dynamic>> analyzeFood(Uint8List imageBytes) async {
    try {
      final prompt = TextPart('''
Analyze the food in this image.

Return ONLY valid JSON with these fields:

{
  "foodName": "Food name",
  "ingredients": ["ingredient 1", "ingredient 2"],
  "portionGrams": 250,
  "calories": 350,
  "protein": 20,
  "carbs": 40,
  "fat": 12,
  "isIdentified": true,
  "confidence": "medium"
}

    Rules:
    - All nutrition values must be estimates.
    - Use realistic values based on visible food.
    - Do not invent ingredients that cannot be identified.
    - If food cannot be identified, set isIdentified to false.
    - Return numbers as numbers, not strings.
    - Return JSON only, without markdown.
    - Never return null for calories, protein, carbs, fat, or portionGrams. Always provide a numeric estimate.
    - If the exact value is uncertain, provide your best realistic estimate
    - Estimate fat carefully from the ingredients and cooking methods.
    - Consider cooking oil, fried onions, sauces, and added fats.
    - Do not return 0 fat just because oil is not directly visible.
    - Return 0 only when the food genuinely contains negligible fat.
    - Estimate realistic fat values without inventing ingredients.
''');

      final image = InlineDataPart('image/jpeg', imageBytes);

      final response = await _model.generateContent([
        Content.multi([prompt, image]),
      ]);

      final result = response.text;

      if (result == null || result.trim().isEmpty) {
        throw Exception('Gemini returned an empty response.');
      }

      final jsonResult = jsonDecode(result) as Map<String, dynamic>;
      return jsonResult;
    } catch (e) {
      throw Exception('Food analysis failed: $e');
    }
  }

  Future<Map<String, dynamic>> generateNutritionPlan({
    required Map<String, dynamic> userProfile,
    required Map<String, double> dailyGoals,
  }) async {
    final prompt = TextPart('''
    Create a personalized daily nutrition plan using the user's profile and daily targets.
    User profile: 
    ${jsonEncode(userProfile)}
    Daily nutrition targets:
    ${jsonEncode(dailyGoals)}
    Return ONLY valid JSON using exactly this structure:
    {
      'title': "Personalized Nutrition Plan",
      'goal' : "User goal",
      'dailyCalories' : 2000,
      'protein' : 100,
      'carbs' : 250,
      'fats' : 65,
      'meals' : [
        {
      "name": "Oatmeal with eggs",
      "mealType": "Breakfast",
      "description": "Oats, milk and boiled eggs with realistic portions",
      "calories": 450,
      "protein": 25,
      "carbs": 50,
      "fats": 15
    },
    {
      "name": "Grilled chicken",
      "mealType": "Lunch",
      "description": "Grilled chicken, rice and vegetables",
      "calories": 650,
      "protein": 40,
      "carbs": 70,
      "fats": 18
    },
    {
      "name": "Fruit and yogurt",
      "mealType": "Snack",
      "description": "Plain yogurt and fresh fruit",
      "calories": 200,
      "protein": 10,
      "carbs": 30,
      "fats": 5
    },
    {
      "name": "Grilled fish",
      "mealType": "Dinner",
      "description": "Fish with vegetables and potatoes",
      "calories": 700,
      "protein": 25,
      "carbs": 100,
      "fats": 27
    }
  ]
  }
  Rules:
  - Create exactly 3 main meals and 1 snack.
  - Personalize food choices and portions using the user's age, weight, height, gender, activity level and goal.
  - Respect dietary restrictions if provided.
  - Keep total meal calories and macros close to the daily targets.
  - Use realistic portions and nutritional estimates.
  - Return numeric values as numbers, not strings.
  - Do not include extra fields.
  - Return valid JSON only, without markdown.
    ''');
    final response = await _model.generateContent([Content.text(prompt.text)]);
    final result = response.text;
    if (result == null || result.trim().isEmpty) {
      throw Exception('Gemini returned an empty nutrition plan.');
    }
    return jsonDecode(result) as Map<String, dynamic>;
  }

  Future<String> askCoach({
    required String question,
    List<Map<String, String>> conversationHistory = const [],
  }) async {
    try {
      final historyText = conversationHistory.map((message) {
        final role = message['role'] == 'user' ? 'User' : 'CalorAI Coach';
        return '$role: ${message['text']}';
      }).join('\n');

      final prompt = '''
      You are CalorAI, a friendly AI nutrition coach.
      Rules:
      - Answer nutrition questions clearly and practically.
      - Help with calories, protein, carbs, fats, and healthy meals.
      - Give realistic and useful food suggestions.
      - Do not claim nutrition estimates are exact.
      - Do not diagnose diseases or prescribe medication.
      - For medical concerns, recommend consulting a qualified healthcare professional.
      - Answer in the same language used by the user.
      - Only discuss topics related to nutrition, food, healthy eating, and meal planning.
      - If the user asks about anything unrelated to nutrition or food, politely explain that you are a nutrition coach and can only help with nutrition-related questions.
      - Keep answers concise and easy to understand.
      Previous conversation:
      $historyText
      User question:
      $question
      ''';
      final response = await _model.generateContent([Content.text(prompt)]);
      final answer = response.text;
      if (answer == null || answer.trim().isEmpty) {
        throw Exception('Gemini returned an empty answer.');
      }
      return answer.trim();
    } catch (e) {
      throw Exception('Coach response failed: $e');
    }
  }
}
