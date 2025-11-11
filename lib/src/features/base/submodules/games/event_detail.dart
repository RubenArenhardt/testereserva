import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';
import 'package:partidahora/src/core/models/games_model.dart';
import 'package:partidahora/src/core/services/users_services.dart';
import 'package:partidahora/src/core/stores/user_store.dart';
import 'package:partidahora/src/core/stores/games_store.dart';
import 'package:partidahora/src/core/ui/game_card.dart';
import 'package:partidahora/src/core/ui/user_card.dart';
import 'package:partidahora/src/core/ui/user_card_list.dart';

import 'invite_page.dart';

class EventDetailPage extends StatefulWidget {
  final GameCardViewModel game;

  const EventDetailPage({super.key, required this.game});

  @override
  State<EventDetailPage> createState() => _EventDetailPageState();
}

class _EventDetailPageState extends State<EventDetailPage> {
  int _index = 0;

  final List<UserCardViewModel> _confirmed = [];
  final List<UserCardViewModel> _pending = [];

  void _goTo(int index) {
    setState(() => _index = index);
  }

  void _toggleParticipant(UserCardViewModel p, bool currentlyConfirmed) {
    setState(() {
      if (currentlyConfirmed) {
        _confirmed.remove(p);
        _pending.add(p);
      } else {
        _pending.remove(p);
        _confirmed.add(p);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final gamesStore = Modular.get<GamesStore>();
    final UsersServices usersServices = Modular.get<UsersServices>();
    final userStore = Modular.get<UserStore>();

    final GamesModel game = gamesStore.findGame(widget.game.id);

    if (_confirmed.isEmpty && _pending.isEmpty) {
      game.participantes.forEach((userId, status) async {
        final a = await usersServices.getUserById(userId);
        if (a == null) return;
        final user = a;
        final userVm = UserCardViewModel(
          id: user.id,
          name: user.name,
          birthDate: user.birthDate,
          gender: user.gender,
        );
        if (status == 'confirmado') {
          _confirmed.add(userVm);
        } else if (status == 'aguardando') {
          _pending.add(userVm);
        }
        setState(() {});
      });
    }

    // final theme = Theme.of(context);
    final List<UserCardViewModel> items = _index == 0 ? _confirmed : _pending;
    final currentUser = userStore.userFirebase;
    final isHost = currentUser != null && game.host == currentUser.uid;
    final isParticipant =
        currentUser != null && 
        game.participantes.containsKey(currentUser.uid) && 
        (game.participantes[currentUser.uid] == 'confirmado' || 
        game.participantes[currentUser.uid] == 'aguardando');

    return Scaffold(
      appBar: AppBar(title: const Text('Detalhes do jogo'), centerTitle: true),
      body: Column(
        children: [
          GameCard(viewModel: widget.game, margin: const EdgeInsets.all(12)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Row(
              children: [
                Expanded(
                  child: _SelectorButton(
                    label: 'Confirmados',
                    selected: _index == 0,
                    onPressed: () => _goTo(0),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _SelectorButton(
                    label: 'Aguardando',
                    selected: _index == 1,
                    onPressed: () => _goTo(1),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Expanded(
            child: UserCardList(
              items: items,
              isForSelection: false,
              onButtonTap: isHost
                  ? (value) {
                      gamesStore.updateParticipantStatus(
                        widget.game.id,
                        value.id,
                        _index == 0 ? 'aguardando' : 'confirmado',
                      );
                      _toggleParticipant(value, _index == 0);
                    }
                  : null,
            ),
          ),
          if (isHost)
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    final user = userStore.user;
                    if (user == null) return;
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => InvitePage(game: game),
                      ),
                    );
                  },
                  child: const Text('Convidar'),
                ),
              ),
            ),
          if (!isParticipant && currentUser != null)
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    gamesStore.requestToJoinGame(game.id!, currentUser.uid);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Pedido de participação enviado!'),
                      ),
                    );
                    Modular.to.pop();
                  },
                  child: const Text('Pedir para participar'),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _SelectorButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback? onPressed;

  const _SelectorButton({
    required this.label,
    this.selected = false,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeInOut,
      height: 40,
      decoration: BoxDecoration(
        color: selected
            ? theme.colorScheme.primary.withAlpha(12)
            : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: selected ? theme.colorScheme.primary : Colors.grey.shade300,
          width: 1,
        ),
      ),
      child: TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          foregroundColor: selected
              ? theme.colorScheme.primary
              : theme.textTheme.bodyMedium?.color,
          padding: const EdgeInsets.symmetric(horizontal: 12),
        ),
        child: Text(label),
      ),
    );
  }
}
