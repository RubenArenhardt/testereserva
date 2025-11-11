import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:partidahora/src/core/models/user_model.dart';

class UsersServices {
  final _firestore = FirebaseFirestore.instance;

  Future<UserModel?> getUserById(String id) async {
    try {
      var querySnapshot = await _firestore.collection('users').doc(id).get();
      if (querySnapshot.exists) {
        return UserModel.fromMap(querySnapshot.data()!, id: querySnapshot.id);
      } else {
        return null;
      }
    } catch (e) {
      print('Failed to fetch users by IDs: $e');
      return null;
    }
  }

  Future<List<UserModel>> getUsers() async {
    try {
      var querySnapshot = await _firestore.collection('users').get();
      return querySnapshot.docs
          .map((doc) => UserModel.fromMap(doc.data(), id: doc.id))
          .toList();
    } catch (e) {
      print('Failed to fetch all users: $e');
      return [];
    }
  }
}
