import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';
import 'package:partidahora/src/features/auth/services/auth_service.dart';
import 'package:partidahora/src/features/auth/ui/text_input.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _authService = Modular.get<AuthService>();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    final user = await _authService.signInWithEmailAndPassword(
      _emailController.text.trim(),
      _passwordController.text.trim(),
    );

    if (user != null && mounted) {
      Modular.to.navigate('/base/games/myGames');
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Email ou senha inválidos.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'PARTIDAHORA',
                style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 48),
              TextInput(
                controller: _emailController,
                label: 'E-mail',
                hintText: 'Ex jogao@email.com',
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 16.0),
              TextInput(
                controller: _passwordController,
                label: 'Senha',
                hintText: '******',
                isPassword: true,
                keyboardType: TextInputType.visiblePassword,
              ),
              const SizedBox(height: 28.0),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _login,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF76777E),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30.0),
                    ),
                  ),
                  child: const Text(
                    'Entrar',
                    style: TextStyle(fontSize: 18, color: Color(0xFF0E0F10)),
                  ),
                ),
              ),
              const SizedBox(height: 18.0),
              TextButton(
                onPressed: () {
                  Modular.to.navigate('/signup');
                },
                child: const Text(
                  "Não possui uma conta? Cadastre-se",
                  style: TextStyle(color: Color(0xFF76777E)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
