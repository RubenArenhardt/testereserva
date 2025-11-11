import 'package:flutter_modular/flutter_modular.dart';
import 'package:partidahora/src/features/base/base_page.dart';
import 'package:partidahora/src/features/base/submodules/games/games_module.dart';
import 'package:partidahora/src/features/base/submodules/social/social_module.dart';
import 'package:partidahora/src/features/base/submodules/user/user_module.dart';

class BaseModule extends Module{
  @override
  void routes(RouteManager r) {
    r.child('/', child: (context) => const BasePage(), 
    children: [
      ModuleRoute('/games', module: GamesModule()),
      ModuleRoute('/user', module: UserModule()),
      ModuleRoute('/social', module: SocialModule())
    ]);
  }
}