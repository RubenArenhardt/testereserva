import 'package:flutter_modular/flutter_modular.dart';
import 'package:partidahora/src/features/auth/login_screen.dart';
import 'package:partidahora/src/features/auth/signup_screen.dart';
import 'package:partidahora/src/features/auth/user_page.dart';

class UserModule extends Module {
  @override
  void routes(RouteManager r) {
    r.child('/', child: (context) => const UserMain());
    r.child('/login', child: (context) => const LoginScreen());
    r.child('/signup', child: (context) => const SignupScreen());
  }
}