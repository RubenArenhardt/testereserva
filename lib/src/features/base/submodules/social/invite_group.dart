import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';
import 'package:partidahora/src/core/models/grupo_model.dart';
import 'package:partidahora/src/core/services/users_services.dart';
import 'package:partidahora/src/core/stores/grupos_store.dart';
import 'package:partidahora/src/core/stores/user_store.dart';
import 'package:partidahora/src/core/ui/user_card.dart';
import 'package:partidahora/src/core/ui/user_card_list.dart';

class InviteGroupPage extends StatefulWidget {
  final GrupoModel group;

  const InviteGroupPage({super.key, required this.group});

  @override
  State<InviteGroupPage> createState() => _InviteGroupPageState();
}

class _InviteGroupPageState extends State<InviteGroupPage> {
  final _userStore = Modular.get<UserStore>();
  final _usersServices = Modular.get<UsersServices>();
  final _gruposStore = Modular.get<GruposStore>();

  List<UserCardViewModel> _friends = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadFriends();
  }

  Future<void> _loadFriends() async {
    setState(() => _isLoading = true);

    final currentUser = _userStore.user;
    if (currentUser == null) {
      setState(() => _isLoading = false);
      return;
    }

    final allUsers = await _usersServices.getUsers();
    final availableUsers = allUsers.where((user) {
      return !widget.group.membros.contains(user.id) &&
          user.id != currentUser.id;
    }).toList();

    if (mounted) {
      setState(() {
        _friends = availableUsers
            .map(
              (user) => UserCardViewModel(
                id: user.id,
                name: user.name,
                birthDate: user.birthDate,
                gender: user.gender,
              ),
            )
            .toList();
        _isLoading = false;
      });
    }
  }

  Future<void> _sendInvite(UserCardViewModel friend) async {
    await _gruposStore.sendGroupInvite(widget.group.id!, friend.id);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Convite enviado para ${friend.name}!'),
          backgroundColor: Colors.green,
        ),
      );
      Modular.to.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Convidar para o Grupo')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : UserCardList(
              items: _friends,
              isForSelection: true,
              onButtonTap: _sendInvite,
            ),
    );
  }
}
