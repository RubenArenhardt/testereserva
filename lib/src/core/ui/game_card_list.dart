import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';
import 'package:partidahora/src/core/ui/game_card.dart';

class GameCardList extends StatelessWidget {
  final List<GameCardViewModel> items;
  final ValueChanged<GameCardViewModel>? onCardTap;
  final EdgeInsetsGeometry padding;

  const GameCardList({
    super.key,
    required this.items,
    this.onCardTap,
    this.padding = const EdgeInsets.only(bottom: 12),
  });

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: padding,
      physics: const BouncingScrollPhysics(),
      itemCount: items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 4),
      itemBuilder: (context, index) {
        final vm = items[index];
        return GameCard(
          viewModel: vm,
          onTap: () {
            onCardTap?.call(vm);
            Modular.to.pushNamed('/base/games/event', arguments: vm);
          },
        );
      },
    );
  }
}