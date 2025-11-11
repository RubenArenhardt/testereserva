import 'package:flutter_modular/flutter_modular.dart';
import 'package:partidahora/src/core/ui/game_card.dart';
import 'package:partidahora/src/features/base/submodules/games/add_game.dart';
import 'package:partidahora/src/features/base/submodules/games/event_detail.dart';
import 'package:partidahora/src/features/base/submodules/games/my_games.dart';

class GamesModule extends Module {
  @override
  void routes(RouteManager r) {
    r.child(
      '/myGames',
      child: (context) => const MyGames(),
      transition: TransitionType.fadeIn,
      duration: const Duration(milliseconds: 250),
    );

    r.child(
      '/event',
      child: (context) {
        final vm = r.args.data as GameCardViewModel?;
        if (vm == null) {
          return const MyGames();
        }
        return EventDetailPage(game: vm);
      },
      transition: TransitionType.fadeIn,
      duration: const Duration(milliseconds: 250),
    );

    r.child(
      '/addGame',
      child:(context) => AddGameScreen(),
      transition: TransitionType.fadeIn,
      duration: const Duration(milliseconds: 250),
    );
  }

}