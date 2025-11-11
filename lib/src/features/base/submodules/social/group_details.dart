import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';
import 'package:partidahora/src/core/services/users_services.dart';
import 'package:partidahora/src/core/stores/grupos_store.dart';
import 'package:partidahora/src/core/stores/user_store.dart';
import 'package:partidahora/src/core/ui/group_card.dart';
import 'package:partidahora/src/core/ui/user_card.dart';
import 'package:partidahora/src/core/ui/user_card_list.dart';
import 'package:partidahora/src/features/base/submodules/social/invite_group.dart';

class GroupDetailsPage extends StatefulWidget {
  final GroupCardViewModel group;

  const GroupDetailsPage({super.key, required this.group});

  @override
  State<GroupDetailsPage> createState() => _GroupDetailsPageState();
}

class _GroupDetailsPageState extends State<GroupDetailsPage> {
  final _gruposStore = Modular.get<GruposStore>();
  final _userStore = Modular.get<UserStore>();
  final _usersServices = Modular.get<UsersServices>();

  final List<UserCardViewModel> _members = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadMembers();
  }

  Future<void> _loadMembers() async {
    setState(() {
      _isLoading = true;
    });

    final grupo = _gruposStore.findGrupo(widget.group.id!);
    if (grupo == null) {
      // Handle group not found
      setState(() {
        _isLoading = false;
      });
      return;
    }

    final memberViewModels = <UserCardViewModel>[];
    for (final memberId in grupo.membros) {
      final userModel = await _usersServices.getUserById(memberId);
      if (userModel != null) {
        memberViewModels.add(
          UserCardViewModel(
            id: userModel.id,
            name: userModel.name,
            birthDate: userModel.birthDate,
            gender: userModel.gender,
          ),
        );
      }
    }

    if (mounted) {
      setState(() {
        _members.clear();
        _members.addAll(memberViewModels);
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = _userStore.userFirebase;
    final grupo = _gruposStore.findGrupo(widget.group.id!);
    final isCreator =
        currentUser != null &&
        grupo != null &&
        grupo.criadorId == currentUser.uid;

    return Scaffold(
      appBar: AppBar(title: const Text('Detalhes do Grupo'), centerTitle: true),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : grupo == null
          ? const Center(child: Text('Grupo não encontrado.'))
          : Column(
              children: [
                GroupCard(
                  viewModel: widget.group,
                  margin: const EdgeInsets.all(12),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.0,
                    vertical: 8.0,
                  ),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Membros',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: UserCardList(
                    items: _members,
                    isForSelection: false,
                    onButtonTap: null,
                  ),
                ),
                if (isCreator)
                  Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  InviteGroupPage(group: grupo),
                            ),
                          );
                        },
                        child: const Text('Convidar'),
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}
