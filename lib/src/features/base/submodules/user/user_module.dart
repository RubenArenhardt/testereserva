import 'package:flutter_modular/flutter_modular.dart';
import 'package:partidahora/src/features/base/submodules/user/my_profile.dart';

class UserModule extends Module {
  @override
  void routes(RouteManager r) {
    r.child(
      '/myProfile',
      child: (context) => const MyProfile(),
      transition: TransitionType.fadeIn,
      duration: const Duration(milliseconds: 250),
    );
  }

}