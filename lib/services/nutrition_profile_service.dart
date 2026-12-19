import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:calor_ai/models/nutrition_profile_model.dart';

class NutritionProfileService {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  Future<void> saveProfile({
    required String userId,
    required NutritionProfile profile,
  }) async {
    await firestore.collection('users').doc(userId).set({
      'nutritionProfile': profile.toJson(),
    }, SetOptions(merge: true));
  }

  Future<NutritionProfile?> getProfile(String userId) async {
    final doc = await firestore.collection('users').doc(userId).get();
    if (!doc.exists) {
      return null;
    }
    final data = doc.data();
    if (data == null || data['nutritionProfile'] == null) {
      return null;
    }
    return NutritionProfile.fromJson(
      Map<String, dynamic>.from(data['nutritionProfile']),
    );
  }
}
