import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';
import 'package:partidahora/src/core/models/games_model.dart';
import 'package:partidahora/src/core/models/user_model.dart';
import 'package:partidahora/src/core/services/users_services.dart';
import 'package:partidahora/src/core/stores/games_store.dart';
import 'package:partidahora/src/core/ui/user_card.dart';
import 'package:partidahora/src/core/ui/user_card_list.dart';

class InvitePage extends StatefulWidget {
  final GamesModel game;

  const InvitePage({super.key, required this.game});

  @override
  State<InvitePage> createState() => _InvitePageState();
}

class _InvitePageState extends State<InvitePage> {
  late Future<List<UserModel>> _usersFuture;

  @override
  void initState() {
    super.initState();
    _usersFuture = _loadAndFilterUsers();
  }

  Future<List<UserModel>> _loadAndFilterUsers() async {
    final usersServices = Modular.get<UsersServices>();
    final allUsers = await usersServices.getUsers();
    final game = widget.game;

    final filteredList = allUsers.where((user) {
      if (game.participantes.containsKey(user.id)) {
        return false;
      }

      final userAge = DateTime.now().difference(user.birthDate).inDays ~/ 365;
      final minAge = game.regras['faixaEtariaMinima'] ?? 0;
      final maxAge = game.regras['faixaEtariaMaxima'] ?? 0;
      final genderRule = game.regras['SeparacaoPorGenero'] ?? 'misto';

      if (userAge < minAge || (maxAge != 0 && userAge > maxAge)) {
        return false;
      }
      if (genderRule != 'misto' && genderRule != user.gender) {
        return false;
      }
      return true;
    }).toList();

    return filteredList;
  }

  @override
  Widget build(BuildContext context) {
    final gamesStore = Modular.get<GamesStore>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Convidar Jogadores'),
        centerTitle: true,
      ),
      body: FutureBuilder<List<UserModel>>(
        future: _usersFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return const Center(child: Text('Erro ao carregar usuários.'));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Text('Nenhum jogador elegível encontrado.'),
            );
          }

          final users = snapshot.data!;

          final userViewModels = users.map((user) {
            return UserCardViewModel(
              id: user.id,
              name: user.name,
              birthDate: user.birthDate,
              gender: user.gender,
            );
          }).toList();

          return UserCardList(
            items: userViewModels,
            isForSelection: true,
            onButtonTap: (userVm) {
              if (widget.game.id != null) {
                gamesStore.inviteUserToGame(widget.game.id!, userVm.id);
              }
            },
            padding: const EdgeInsets.all(12),
          );
        },
      ),
    );
  }
}
