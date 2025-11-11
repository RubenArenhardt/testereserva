import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_modular/flutter_modular.dart';
import 'package:partidahora/firebase_options.dart';
import 'package:partidahora/src/core/services/users_services.dart';
import 'package:partidahora/src/core/stores/estabelecimentos_store.dart';
import 'package:partidahora/src/core/stores/games_store.dart';
import 'package:partidahora/src/core/stores/grupos_store.dart';
import 'package:partidahora/src/core/stores/user_store.dart';
import 'package:partidahora/src/features/auth/services/auth_service.dart';
import 'package:partidahora/src/features/auth/user_module.dart';
import 'package:partidahora/src/features/base/base_module.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(ModularApp(module: AppModule(), child: const AppWidget()));
}
     
class AppModule extends Module {
  @override
  void binds(i) {
    i.addSingleton(UserStore.new);
    i.addSingleton(AuthService.new);
    i.addSingleton(EstabelecimentoStore.new);
    i.addSingleton(GamesStore.new);
    i.addSingleton(UsersServices.new);
    i.addSingleton(GruposStore.new);
  }

  @override
  void routes(r) {
    r.module('/', module: UserModule());
    r.module('/base', module: BaseModule());
  }
}

class AppWidget extends StatelessWidget {
  const AppWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'PARTIDAHORA',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      routerConfig: Modular.routerConfig,
    );
  }
}
