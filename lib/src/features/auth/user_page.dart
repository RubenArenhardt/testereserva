import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';
import 'package:partidahora/src/core/stores/user_store.dart';

class UserMain extends StatefulWidget {
  const UserMain({super.key});

  @override
  State<UserMain> createState() => _UserMainState();
}

class _UserMainState extends State<UserMain> {
  final userState = Modular.get<UserStore>();

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: userState,
      builder: (context, child) {
        if (userState.user != null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            Modular.to.navigate('/base');
          });
          return const SizedBox.shrink();
        } else {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            Modular.to.navigate('/login');
          });
          return const RouterOutlet();
        }
      },
    );
  }
}
