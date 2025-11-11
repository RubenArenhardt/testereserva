import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:partidahora/src/core/models/estabelecimento.dart';

class EstabelecimentoStore extends ChangeNotifier {
  final _firebaseFirestore = FirebaseFirestore.instance;

  bool isLoading = false;
  String errorMessage = '';
  List<EstabelecimentoModel> estabelecimentos = [];

  Future<void> fetchEstabelecimentos() async {
    isLoading = true;
    errorMessage = '';
    try {
      var querySnapshot = await _firebaseFirestore
          .collection('estabelecimentos')
          .get();
      estabelecimentos = querySnapshot.docs
          .map((doc) => EstabelecimentoModel.fromMap(doc.data(), id: doc.id))
          .toList();
    } catch (e) {
      errorMessage = 'Failed to fetch estabelecimentos: $e';
      print(errorMessage);
    } finally {
      isLoading = false;
    }
  }

  Future<void> addReserva(
      {required String estabelecimentoId,
      required Map<String, dynamic> reserva}) async {
    try {
      await _firebaseFirestore
          .collection('estabelecimentos')
          .doc(estabelecimentoId)
          .update({
        'reservas.${reserva.keys.first}': reserva.values.first,
      });

      final index =
          estabelecimentos.indexWhere((est) => est.id == estabelecimentoId);
      if (index != -1) {
        final oldEstabelecimento = estabelecimentos[index];
        final newReservas =
            Map<String, dynamic>.from(oldEstabelecimento.reservas ?? {});
        newReservas[reserva.keys.first] = reserva.values.first;
        estabelecimentos[index] =
            oldEstabelecimento.copyWith(reservas: newReservas);
        notifyListeners();
      }
    } catch (e) {
      print('Failed to add reserva: $e');
    }
  }

  EstabelecimentoModel findEstabelecimento(String id) {
    return estabelecimentos.firstWhere((est) => est.id == id);
  }
}
