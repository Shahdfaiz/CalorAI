import 'package:firebase_auth/firebase_auth.dart';
import 'package:calor_ai/services/user_service.dart';

class AuthService {
  final FirebaseAuth firebaseAuth = FirebaseAuth.instance;
  final UserService userService = UserService();
  Future<UserCredential> signUp(
    String name,
    String email,
    String password,
  ) async {
    UserCredential userCredential = await firebaseAuth
        .createUserWithEmailAndPassword(email: email, password: password);
    await userCredential.user!.updateDisplayName(name);
    await userService.saveUserData(
      uid: userCredential.user!.uid,
      name: name,
      email: email,
    );
    return userCredential;
  }

  Future<UserCredential> login(String email, String password) async {
    UserCredential userCredential = await firebaseAuth
        .signInWithEmailAndPassword(email: email, password: password);
    return userCredential;
  }

  Future<void> logout() async {
    await firebaseAuth.signOut();
  }
}
