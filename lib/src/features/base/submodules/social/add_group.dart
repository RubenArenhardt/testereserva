import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';
import 'package:partidahora/src/core/models/grupo_model.dart';
import 'package:partidahora/src/core/stores/grupos_store.dart';
import 'package:partidahora/src/core/stores/user_store.dart';

class AddGroupPage extends StatefulWidget {
  const AddGroupPage({super.key});

  @override
  State<AddGroupPage> createState() => _AddGroupPageState();
}

class _AddGroupPageState extends State<AddGroupPage> {
  final _formKey = GlobalKey<FormState>();
  final _gruposStore = Modular.get<GruposStore>();
  final _userStore = Modular.get<UserStore>();

  String _nome = '';
  String _esporte = 'Futsal';
  bool _isPrivate = false;

  final List<String> _esportes = const [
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

  Future<void> _createGroup() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();

      final currentUser = _userStore.userFirebase;
      if (currentUser == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Você precisa estar logado para criar um grupo.'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      final newGroup = GrupoModel(
        nome: _nome,
        esporte: _esporte,
        membros: [currentUser.uid],
        isPrivate: _isPrivate,
        criadorId: currentUser.uid,
      );

      await _gruposStore.addGrupo(newGroup);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Grupo criado com sucesso!'),
            backgroundColor: Colors.green,
          ),
        );
        Modular.to.pop();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Criar Novo Grupo')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'Nome do Grupo',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Por favor, insira um nome para o grupo.';
                  }
                  return null;
                },
                onSaved: (value) {
                  _nome = value!;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _esporte,
                decoration: const InputDecoration(
                  labelText: 'Esporte',
                  border: OutlineInputBorder(),
                ),
                items: _esportes.map((String sport) {
                  return DropdownMenuItem<String>(
                    value: sport,
                    child: Text(sport),
                  );
                }).toList(),
                onChanged: (newValue) {
                  setState(() {
                    _esporte = newValue!;
                  });
                },
              ),
              const SizedBox(height: 16),
              SwitchListTile(
                title: const Text('Grupo Privado'),
                subtitle: const Text(
                  'Apenas membros podem ver os detalhes e convidar outros.',
                ),
                value: _isPrivate,
                onChanged: (bool value) {
                  setState(() {
                    _isPrivate = value;
                  });
                },
                contentPadding: EdgeInsets.zero,
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _createGroup,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: const Text('Criar Grupo'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
