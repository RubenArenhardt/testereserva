import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';
import 'package:partidahora/src/core/models/games_model.dart';
import 'package:partidahora/src/core/stores/estabelecimentos_store.dart';
import 'package:partidahora/src/core/stores/games_store.dart';
import 'package:partidahora/src/core/stores/user_store.dart';
import 'package:partidahora/src/core/ui/game_card_list.dart';
import 'package:partidahora/src/core/ui/list_selector.dart';
import 'package:partidahora/src/core/ui/search_bar.dart';
import 'package:partidahora/src/core/ui/game_card.dart';

class MyGames extends StatefulWidget {
  const MyGames({super.key});

  @override
  State<StatefulWidget> createState() => _MyGameState();
}

class _MyGameState extends State<MyGames> with WidgetsBindingObserver {
  final gamesStore = Modular.get<GamesStore>();
  final estStore = Modular.get<EstabelecimentoStore>();
  final userStore = Modular.get<UserStore>();

  late List<GamesModel> lista;
  late List<GamesModel> myGames;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    lista = gamesStore.games;
    myGames = [];
    if (lista.isEmpty) {
      updateLista();
    }
    _updateMyGames();
    userStore.addListener(_updateMyGames);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    userStore.removeListener(_updateMyGames);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      if (mounted) {
        setState(() {
          _updateMyGames();
        });
      }
    }
  }

  void _updateMyGames() {
    if (userStore.user != null) {
      setState(() {
        myGames = gamesStore.games
            .where((game) => game.participantes.containsKey(userStore.user!.id))
            .toList();
      });
    }
  }

  updateLista() async {
    await gamesStore.fetchGames();
    await estStore.fetchEstabelecimentos();
    setState(() {
      lista = gamesStore.games;
      _updateMyGames();
    });
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = userStore.user;

    final filteredList = lista.where((game) {
      if (game.isInvitesOnly) {
        return false;
      }

      if (currentUser != null) {
        final userAge =
            DateTime.now().difference(currentUser.birthDate).inDays ~/ 365;
        final minAge = game.regras['faixaEtariaMinima'] ?? 0;
        final maxAge = game.regras['faixaEtariaMaxima'] ?? 0;
        final genderRule = game.regras['SeparacaoPorGenero'] ?? 'misto';

        if (userAge < minAge || (maxAge != 0 && userAge > maxAge)) {
          return false;
        }
        if (genderRule != 'misto' && genderRule != currentUser.gender) {
          return false;
        }
      }
      return true;
    }).toList();

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Modular.to.pushNamed('/base/games/addGame');
        },
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          const SearchBarWithFilter(),
          Expanded(
            child: ListSelector(
              builder: {
                'Meus Jogos': GameCardList(
                  items: myGames.map((game) {
                    return GameCardViewModel(
                      id: game.id!,
                      name: "${game.esporte} em ${game.cidade}",
                      location: estStore
                          .findEstabelecimento(game.estabelecimentoId)
                          .nome,
                      date: game.dthrIni,
                      players: game.participantes.length,
                    );
                  }).toList(),
                ),
                'Buscar': GameCardList(
                  items: filteredList.map((game) {
                    return GameCardViewModel(
                      id: game.id!,
                      name: "${game.esporte} em ${game.cidade}",
                      location: estStore
                          .findEstabelecimento(game.estabelecimentoId)
                          .nome,
                      date: game.dthrIni,
                      players: game.participantes.length,
                    );
                  }).toList(),
                  onCardTap: (vm) {},
                ),
              },
            ),
          ),
        ],
      ),
    );
  }
}
