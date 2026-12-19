import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:calor_ai/models/meal_model.dart';

class MealService {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  Future<void> addMeal({required String userId, required Meal meal}) async {
    await firestore
        .collection('users')
        .doc(userId)
        .collection('meals')
        .doc(meal.id)
        .set(meal.toJson());
  }

  Future<List<Meal>> getMeals(String userId) async {
    final snapShot = await firestore
        .collection('users')
        .doc(userId)
        .collection('meals')
        .get();

    return snapShot.docs.map((doc) => Meal.fromJson(doc.data())).toList();
  }

  Future<void> deleteMeal({
    required String userId,
    required String mealId,
  }) async {
    await firestore
        .collection('users')
        .doc(userId)
        .collection('meals')
        .doc(mealId)
        .delete();
  }
}
