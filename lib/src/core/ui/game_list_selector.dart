import 'package:flutter/material.dart';
import 'package:partidahora/src/core/ui/game_card.dart';
import 'package:partidahora/src/core/ui/game_card_list.dart';

class GameListSelector extends StatefulWidget {
  final List<GameCardViewModel> myGames;
  final List<GameCardViewModel> allGames;
  final ValueChanged<int>? onTabChanged;

  const GameListSelector({
    super.key,
    required this.myGames,
    required this.allGames,
    this.onTabChanged,
  });

  @override
  State<GameListSelector> createState() => _GameListSelectorState();
}

class _GameListSelectorState extends State<GameListSelector> {
  late final PageController _pageController;
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: _index);
  }

  void _goTo(int index) {
    setState(() => _index = index);
    widget.onTabChanged?.call(index);
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    // final theme = Theme.of(context);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            children: [
              //TODO Criação de _SelectorButton recebendo 
              //um map ou lista de obj e fazendo .map()
              Expanded(
                child: _SelectorButton(
                  label: 'Meus Jogos',
                  selected: _index == 0,
                  onPressed: () => _goTo(0),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _SelectorButton(
                  label: 'Buscar',
                  selected: _index == 1,
                  onPressed: () => _goTo(1),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Expanded(
          child: PageView(
            controller: _pageController,
            onPageChanged: (value) => setState(() => _index = value),
            children: [
              //TODO Receber ditero o widget de lista 
              //pronto em vez de buildar ele aqui com as listas
              GameCardList(items: widget.myGames, onCardTap: (vm) {}),
              GameCardList(items: widget.allGames, onCardTap: (vm) {}),
            ],
          ),
        ),
      ],
    );
  }
}

class _SelectorButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onPressed;

  const _SelectorButton({
    required this.label,
    required this.selected,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeInOut,
      decoration: BoxDecoration(
        color: selected
            ? theme.colorScheme.primary.withAlpha(12)
            : Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(12),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
        border: Border.all(
          color: selected ? theme.colorScheme.primary : Colors.black12,
          width: 1,
        ),
      ),
      child: TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          foregroundColor: selected
              ? theme.colorScheme.primary
              : theme.textTheme.bodyMedium?.color,
          padding: const EdgeInsets.symmetric(vertical: 12),
        ),
        child: Text(label),
      ),
    );
  }
}