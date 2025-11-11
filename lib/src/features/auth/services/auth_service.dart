import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_modular/flutter_modular.dart';
import 'package:partidahora/src/core/stores/user_store.dart';

class AuthService {
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final userState = Modular.get<UserStore>();

  Future<User?> signInWithEmailAndPassword(String email, String password) async {
    try {
      UserCredential result = await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      userState.updateCurrentUser(result.user);
      return result.user;
    } catch (e) {
      print(e.toString());
      return null;
    }
  }

  Future<User?> createUserWithEmailAndPassword(
    String email,
    String password,
    String name,
    String gender,
    DateTime birthDate,
    String city,
    List<String> practicedSports,
  ) async {
    try {
      UserCredential result = await _firebaseAuth
          .createUserWithEmailAndPassword(email: email, password: password);
      User? user = result.user;
      if (user != null) {
        await user.updateDisplayName(name);
        await _firestore.collection('users').doc(user.uid).set({
          'name': name,
          'email': email,
          'gender': gender,
          'birthDate': Timestamp.fromDate(birthDate),
          'city': city,
          'practicedSports': practicedSports,
        });
      }
      userState.updateCurrentUser(user);
      return user;
    } catch (e) {
      print(e.toString());
      return null;
    }
  }

  signOut() async {
    await _firebaseAuth.signOut();
    userState.updateCurrentUser(null);
  }
}
