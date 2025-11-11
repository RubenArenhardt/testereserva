import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';
import 'package:partidahora/src/core/models/grupo_model.dart';
import 'package:partidahora/src/core/stores/grupos_store.dart';
import 'package:partidahora/src/core/stores/user_store.dart';
import 'package:partidahora/src/core/ui/group_card.dart';
import 'package:partidahora/src/core/ui/list_groups.dart';
import 'package:partidahora/src/core/ui/list_selector.dart';
import 'package:partidahora/src/core/ui/search_bar.dart';

class MyGroups extends StatefulWidget {
  const MyGroups({super.key});
  @override
  State<MyGroups> createState() => _MyGroupsState();
}

class _MyGroupsState extends State<MyGroups> {
  final _gruposStore = Modular.get<GruposStore>();
  final _userStore = Modular.get<UserStore>();
  late List<GrupoModel> _allGroups;
  late List<GrupoModel> _myGroups;

  @override
  void initState() {
    super.initState();
    _allGroups = _gruposStore.grupos;
    _myGroups = [];
    if (_allGroups.isEmpty) {
      _fetchGrupos();
    } else {
      _updateMyGroups();
    }
    _userStore.addListener(_updateMyGroups);
  }

  @override
  void dispose() {
    _userStore.removeListener(_updateMyGroups);
    super.dispose();
  }

  Future<void> _fetchGrupos() async {
    await _gruposStore.fetchGrupos();
    if (mounted) {
      setState(() {
        _allGroups = _gruposStore.grupos;
        _updateMyGroups();
      });
    }
  }

  void _updateMyGroups() {
    final currentUser = _userStore.userFirebase;
    if (currentUser == null) return;

    setState(() {
      _myGroups = _allGroups
          .where((group) => group.membros.contains(currentUser.uid))
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Modular.to.pushNamed('/base/social/addGroup');
        },
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          const SearchBarWithFilter(),
          Expanded(
            child: ListSelector(
              builder: {
                'Meus Grupos': GroupCardList(
                  items: _myGroups.map((group) {
                    return GroupCardViewModel(
                      id: group.id,
                      name: group.nome,
                      sport: group.esporte,
                      members: group.membros.length,
                    );
                  }).toList(),
                  onCardTap: (viewModel) {
                    Modular.to.pushNamed(
                      '/base/social/groupDetails',
                      arguments: viewModel,
                    );
                  },
                ),
                'Buscar': GroupCardList(
                  items: _allGroups.map((group) {
                    return GroupCardViewModel(
                      id: group.id,
                      name: group.nome,
                      sport: group.esporte,
                      members: group.membros.length,
                    );
                  }).toList(),
                ),
              },
            ),
          ),
        ],
      ),
    );
  }
}
