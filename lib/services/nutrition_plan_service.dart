import 'package:calor_ai/models/nutrition_plan_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class NutritionPlanService {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  Future<void> savePlan({required NutritionPlanModel plan}) async {
    await firestore
        .collection('users')
        .doc(plan.userId)
        .collection('nutritionPlans')
        .doc(plan.id)
        .set(plan.toJson());
  }

  Future<NutritionPlanModel?> getLatestPlan(String userId) async {
    final snapshot = await firestore
        .collection('users')
        .doc(userId)
        .collection('nutritionPlans')
        .orderBy('createdAt', descending: true)
        .limit(1)
        .get();
    if (snapshot.docs.isEmpty) {
      return null;
    }
    final data = snapshot.docs.first.data();
    return NutritionPlanModel.fromJson(data);
  }

  Future<void> deletePlan({
    required String userId,
    required String planId,
  }) async {
    await firestore
        .collection('users')
        .doc(userId)
        .collection('nutritionPlans')
        .doc(planId)
        .delete();
  }
}
