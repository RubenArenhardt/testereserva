import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';
import 'package:partidahora/src/features/auth/services/auth_service.dart';
import 'package:partidahora/src/features/auth/ui/text_input.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  final List<String> _sportsOptions = const [
    'Futsal',
    'Futebol',
    'Vôlei',
    'Basquete',
    'Tênis',
    'Handebol',
    'Corrida',
    'Natação',
    'Ciclismo',
    'Crossfit',
  ];
  final List<String> _selectedSports = [];

  final Map<String, String> _genderOptions = const {
    'masculino': 'Masculino',
    'feminino': 'Feminino',
    'outro': 'Outro',
  };

  String _selectedGender = 'outro';
  DateTime? _selectedBirthDate;
  String _selectedCity = 'São Paulo';

  final List<String> _cities = const [
    'São Paulo',
    'Rio de Janeiro',
    'Belo Horizonte',
    'Curitiba',
    'Porto Alegre',
    'Salvador',
    'Recife',
    'Fortaleza',
    'Brasília',
  ];

  final _authService = Modular.get<AuthService>();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _signup() async {
    final birthDate = _selectedBirthDate ?? DateTime(2000, 1, 1);
    final sports = _selectedSports;

    final user = await _authService.createUserWithEmailAndPassword(
      _emailController.text.trim(),
      _passwordController.text.trim(),
      _nameController.text.trim(),
      _selectedGender,
      birthDate,
      _selectedCity,
      sports,
    );

    if (user != null && mounted) {
      Modular.to.navigate('/');
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Não foi possível criar o usuário.'),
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
          child: Center(
            child: SingleChildScrollView(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'PARTIDAHORA',
                    style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 48),
                  TextInput(
                    controller: _nameController,
                    label: 'Nome',
                    hintText: 'Ex Joao Silva',
                  ),
                  const SizedBox(height: 16.0),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Gênero',
                      style: const TextStyle(
                        color: Color(0xFF76777E),
                        fontSize: 16,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8.0),
                  Column(
                    children: _genderOptions.entries.map((entry) {
                      return RadioListTile<String>(
                        title: Text(entry.value),
                        value: entry.key,
                        groupValue: _selectedGender,
                        onChanged: (value) {
                          setState(() {
                            _selectedGender = value!;
                          });
                        },
                        contentPadding: EdgeInsets.zero,
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16.0),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Data de Nascimento',
                      style: const TextStyle(
                        color: Color(0xFF76777E),
                        fontSize: 16,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8.0),
                  InkWell(
                    onTap: () async {
                      final now = DateTime.now();
                      final initial =
                          _selectedBirthDate ??
                          DateTime(now.year - 18, now.month, now.day);
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: initial,
                        firstDate: DateTime(1900),
                        lastDate: DateTime(now.year, now.month, now.day),
                      );
                      if (picked != null) {
                        setState(() => _selectedBirthDate = picked);
                      }
                    },
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        vertical: 14,
                        horizontal: 12,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(color: const Color(0xFF76777E)),
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                      child: Text(
                        _selectedBirthDate == null
                            ? 'Selecionar data'
                            : '${_selectedBirthDate!.day.toString().padLeft(2, '0')}/${_selectedBirthDate!.month.toString().padLeft(2, '0')}/${_selectedBirthDate!.year}',
                        style: const TextStyle(color: Color(0xFF76777E)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16.0),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Cidade',
                      style: const TextStyle(
                        color: Color(0xFF76777E),
                        fontSize: 16,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8.0),
                  DropdownButtonFormField<String>(
                    initialValue: _selectedCity,
                    items: _cities
                        .map(
                          (c) => DropdownMenuItem<String>(
                            value: c,
                            child: Text(c),
                          ),
                        )
                        .toList(),
                    onChanged: (v) =>
                        setState(() => _selectedCity = v ?? _selectedCity),
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8.0),
                        borderSide: const BorderSide(color: Color(0xFF76777E)),
                      ),
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 12,
                        horizontal: 12,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16.0),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Esportes praticados',
                      style: const TextStyle(
                        color: Color(0xFF76777E),
                        fontSize: 16,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8.0),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _sportsOptions.map((sport) {
                      final selected = _selectedSports.contains(sport);
                      return FilterChip(
                        label: Text(sport),
                        selected: selected,
                        onSelected: (value) {
                          setState(() {
                            if (value) {
                              _selectedSports.add(sport);
                            } else {
                              _selectedSports.remove(sport);
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () => setState(() => _selectedSports.clear()),
                      child: const Text('Limpar seleção'),
                    ),
                  ),
                  const SizedBox(height: 16.0),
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
                      onPressed: _signup,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF76777E),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30.0),
                        ),
                      ),
                      child: const Text(
                        'Cadastrar',
                        style: TextStyle(
                          fontSize: 18,
                          color: Color(0xFF0E0F10),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18.0),
                  TextButton(
                    onPressed: () {
                      Modular.to.navigate('/login');
                    },
                    child: const Text(
                      "Já possui uma conta? Faça Login",
                      style: TextStyle(color: Color(0xFF76777E)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
