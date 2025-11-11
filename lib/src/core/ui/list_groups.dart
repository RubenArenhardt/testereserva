import 'package:flutter/material.dart';
import 'package:partidahora/src/core/ui/group_card.dart';

class GroupCardList extends StatelessWidget {
  final List<GroupCardViewModel> items;
  final ValueChanged<GroupCardViewModel>? onCardTap;
  final EdgeInsetsGeometry padding;

  const GroupCardList({
    super.key,
    required this.items,
    this.onCardTap,
    this.padding = const EdgeInsets.only(top: 8, bottom: 16),
  });

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return const Center(child: Text('Nenhum grupo encontrado.'));
    }

    return ListView.builder(
      padding: padding,
      itemCount: items.length,
      itemBuilder: (context, index) {
        final viewModel = items[index];
        return GroupCard(
          viewModel: viewModel,
          onTap: onCardTap != null ? () => onCardTap!(viewModel) : null,
        );
      },
    );
  }
}
