import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';
import 'package:partidahora/src/core/models/games_model.dart';
import 'package:partidahora/src/core/stores/estabelecimentos_store.dart';
import 'package:partidahora/src/core/stores/user_store.dart';

class GamesStore extends ChangeNotifier {
  final _firebaseFirestore = FirebaseFirestore.instance;
  final _estabelecimentoStore = Modular.get<EstabelecimentoStore>();

  bool isLoading = false;
  String errorMessage = '';
  List<GamesModel> games = [];

  Future<void> fetchGames() async {
    isLoading = true;
    errorMessage = '';
    try {
      var querySnapshot = await _firebaseFirestore.collection('jogos').get();
      games = querySnapshot.docs
          .map((doc) => GamesModel.fromMap(doc.data(), id: doc.id))
          .toList();
    } catch (e) {
      errorMessage = 'Failed to fetch games: $e';
      print(errorMessage);
    } finally {
      isLoading = false;
    }
  }

  GamesModel findGame(String id) {
    return games.firstWhere((game) => game.id == id);
  }

  Future<void> updateParticipantStatus(
    String gameId,
    String participantId,
    String newStatus,
  ) async {
    isLoading = true;
    notifyListeners();

    try {
      await _firebaseFirestore.collection('jogos').doc(gameId).update({
        'participantes.$participantId': newStatus,
      });

      final gameIndex = games.indexWhere((game) => game.id == gameId);
      if (gameIndex != -1) {
        final oldGame = games[gameIndex];
        final newParticipantes = Map<String, String>.from(
          oldGame.participantes,
        );
        newParticipantes[participantId] = newStatus;
        games[gameIndex] = oldGame.copyWith(participantes: newParticipantes);
        notifyListeners();
      }
    } catch (e) {
      errorMessage = 'Failed to update participant status: $e';
      print(errorMessage);
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addGame(GamesModel game) async {
    isLoading = true;
    notifyListeners();

    try {
      final docRef = await _firebaseFirestore
          .collection('jogos')
          .add(game.toMap());
      final newGame = game.copyWith(id: docRef.id);
      games.add(newGame);

      // Update the establishment's 'reservas'
      await _estabelecimentoStore.addReserva(
        estabelecimentoId: game.estabelecimentoId,
        reserva: {
          game.dthrIni.toIso8601String(): {
            'quadra': 'default', //TODO implementar seleção de quadra
            'gameId': docRef.id,
          },
        },
      );
    } catch (e) {
      errorMessage = 'Failed to add game: $e';
      print(errorMessage);
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> requestToJoinGame(String gameId, String participantId) async {
    isLoading = true;
    notifyListeners();

    try {
      await _firebaseFirestore.collection('jogos').doc(gameId).update({
        'participantes.$participantId': 'aguardando',
      });

      final gameIndex = games.indexWhere((game) => game.id == gameId);
      if (gameIndex != -1) {
        final oldGame = games[gameIndex];
        final newParticipantes = Map<String, String>.from(
          oldGame.participantes,
        );
        newParticipantes[participantId] = 'aguardando';
        games[gameIndex] = oldGame.copyWith(participantes: newParticipantes);
        notifyListeners();
      }
    } catch (e) {
      errorMessage = 'Failed to request to join game: $e';
      print(errorMessage);
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addParticipant(
    String gameId,
    String participantId,
    String status,
  ) async {
    isLoading = true;
    notifyListeners();

    try {
      await _firebaseFirestore.collection('jogos').doc(gameId).update({
        'participantes.$participantId': status,
      });

      final gameIndex = games.indexWhere((game) => game.id == gameId);
      if (gameIndex != -1) {
        final oldGame = games[gameIndex];
        final newParticipantes = Map<String, String>.from(
          oldGame.participantes,
        );
        newParticipantes[participantId] = status;
        games[gameIndex] = oldGame.copyWith(participantes: newParticipantes);
        notifyListeners();
      }
    } catch (e) {
      errorMessage = 'Failed to add participant: $e';
      print(errorMessage);
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> inviteUserToGame(String gameId, String invitedUserId) async {
    isLoading = true;
    notifyListeners();

    try {
      await _firebaseFirestore.collection('jogos').doc(gameId).update({
        'participantes.$invitedUserId': 'convidado',
      });

      final gameIndex = games.indexWhere((game) => game.id == gameId);
      if (gameIndex != -1) {
        final oldGame = games[gameIndex];
        final newParticipants = Map<String, String>.from(oldGame.participantes);
        newParticipants[invitedUserId] = 'convidado';
        games[gameIndex] = oldGame.copyWith(participantes: newParticipants);
      }

      final userStore = Modular.get<UserStore>();
      await userStore.updateUserInvites(invitedUserId, gameId, true);

      notifyListeners();
    } catch (e) {
      errorMessage = 'Failed to invite user to game: $e';
      print(errorMessage);
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
