import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';
import 'package:partidahora/src/core/models/grupo_model.dart';
import 'package:partidahora/src/core/stores/user_store.dart';

class GruposStore extends ChangeNotifier {
  final _firebaseFirestore = FirebaseFirestore.instance;
  final _userStore = Modular.get<UserStore>();

  bool isLoading = false;
  String errorMessage = '';
  List<GrupoModel> grupos = [];

  Future<void> fetchGrupos() async {
    isLoading = true;
    errorMessage = '';
    try {
      var querySnapshot = await _firebaseFirestore.collection('grupos').get();
      grupos = querySnapshot.docs
          .map((doc) => GrupoModel.fromMap(doc.data(), id: doc.id))
          .toList();
    } catch (e) {
      print('Failed to fetch grupos: $e');
    } finally {
      notifyListeners();
    }
  }

  Future<void> addGrupo(GrupoModel grupo) async {
    isLoading = true;
    notifyListeners();
    try {
      final docRef = await _firebaseFirestore
          .collection('grupos')
          .add(grupo.toMap());
      final newGroup = grupo.copyWith(id: docRef.id);
      grupos.add(newGroup);

      // Garante que o campo groupInvites existe para o criador
      await _firebaseFirestore.collection('users').doc(grupo.criadorId).set({
        'groupInvites': {},
      }, SetOptions(merge: true));
    } catch (e) {
      print('Failed to add grupo: $e');
      errorMessage = 'Failed to add grupo: $e';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  GrupoModel? findGrupo(String id) {
    return grupos.firstWhere((grupo) => grupo.id == id);
  }

  Future<void> sendGroupInvite(String groupId, String invitedUserId) async {
    try {
      await _firebaseFirestore.collection('users').doc(invitedUserId).set({
        'groupInvites': {},
      }, SetOptions(merge: true));

      await _firebaseFirestore.collection('users').doc(invitedUserId).update({
        'groupInvites.$groupId': 'pending',
      });
      await _userStore.updateUserGroupInvites(invitedUserId, groupId, true);
    } catch (e) {
      print('Failed to send group invite: $e');
      errorMessage = 'Failed to send group invite: $e';
      notifyListeners();
    }
  }

  Future<void> acceptGroupInvite(String groupId, String userId) async {
    isLoading = true;
    notifyListeners();
    try {
      await _firebaseFirestore.collection('grupos').doc(groupId).update({
        'membros': FieldValue.arrayUnion([userId]),
      });

      await _firebaseFirestore.collection('users').doc(userId).update({
        'groupInvites.$groupId': FieldValue.delete(),
      });

      await fetchGrupos(); 
      await _userStore.updateUserGroupInvites(userId, groupId, false);
    } catch (e) {
      print('Failed to accept group invite: $e');
      errorMessage = 'Failed to accept group invite: $e';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> declineGroupInvite(String groupId, String userId) async {
    try {
      await _firebaseFirestore.collection('users').doc(userId).update({
        'groupInvites.$groupId': FieldValue.delete(),
      });
      await _userStore.updateUserGroupInvites(userId, groupId, false);
    } catch (e) {
      print('Failed to decline group invite: $e');
      notifyListeners();
    }
  }

  Future<void> inviteUserToGroup(String groupId, String invitedUserId) async {
    isLoading = true;
    notifyListeners();

    try {
      final groupIndex = grupos.indexWhere((g) => g.id == groupId);
      if (groupIndex == -1) return;

      final updatedMembros = List<String>.from(grupos[groupIndex].membros);
      if (!updatedMembros.contains(invitedUserId)) {
        updatedMembros.add(invitedUserId);
        await _firebaseFirestore.collection('grupos').doc(groupId).update({
          'membros': updatedMembros,
        });
        grupos[groupIndex] = grupos[groupIndex].copyWith(
          membros: updatedMembros,
        );
      }
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
