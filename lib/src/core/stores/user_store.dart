import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:partidahora/src/core/models/user_model.dart';

class UserStore extends ChangeNotifier {
  final _firebaseAuth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  bool isLoading = false;
  String errorMessage = '';
  UserModel? user;
  User? userFirebase;

  UserStore() {
    userFirebase = _firebaseAuth.currentUser;
    if (userFirebase != null) {
      fetchUserData();
    }
  }

  Future<void> fetchUserData() async {
    try {
      var snapshot = await _firestore
          .collection('users')
          .doc(userFirebase!.uid)
          .get();
      if (snapshot.exists) {
        user = UserModel.fromMap(snapshot.data()!, id: snapshot.id);
      }
    } catch (e) {
      errorMessage = 'Failed to fetch user data: $e';
    } finally {
      notifyListeners();
    }
  }

  updateCurrentUser(User? newUser) {
    userFirebase = newUser;
    if (userFirebase != null) {
      fetchUserData();
    } else {
      user = null;
      notifyListeners();
    }
  }

  Future<void> updateUserInvites(String userId, String gameId, bool add) async {
    isLoading = true;
    notifyListeners();
    try {
      if (add) {
        await _firestore.collection('users').doc(userId).update({
          'invites.$gameId': true,
        });
      } else {
        await _firestore.collection('users').doc(userId).update({
          'invites.$gameId': FieldValue.delete(),
        });
      }

      if (user != null && user!.id == userId) {
        final newInvites = Map<String, dynamic>.from(user!.invites);
        if (add) {
          newInvites[gameId] = true;
        } else {
          newInvites.remove(gameId);
        }
        user = user!.copyWith(invites: newInvites);
      }
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateUserGroupInvites(
    String userId,
    String groupId,
    bool add,
  ) async {
    isLoading = true;
    notifyListeners();
    try {
      if (add) {
        await _firestore.collection('users').doc(userId).update({
          'groupInvites.$groupId': 'pending',
        });
      } else {
        await _firestore.collection('users').doc(userId).update({
          'groupInvites.$groupId': FieldValue.delete(),
        });
      }

      if (user != null && user!.id == userId) {
        final newGroupInvites = Map<String, dynamic>.from(user!.groupInvites);
        add
            ? newGroupInvites[groupId] = 'pending'
            : newGroupInvites.remove(groupId);
        user = user!.copyWith(groupInvites: newGroupInvites);
      }
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
