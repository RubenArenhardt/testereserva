import 'package:flutter/material.dart';
// import 'package:flutter_modular/flutter_modular.dart';
import 'package:partidahora/src/core/ui/user_card.dart';

class UserCardList extends StatelessWidget {
  final List<UserCardViewModel> items;
  final ValueChanged<UserCardViewModel>? onCardTap;
  final EdgeInsetsGeometry padding;
  final bool isForSelection;
  final ValueChanged<UserCardViewModel>? onButtonTap;
  final String? buttonText;

  const UserCardList({
    super.key,
    required this.items,
    this.onCardTap,
    this.padding = const EdgeInsets.only(bottom: 12),
    this.isForSelection = false,
    this.onButtonTap,
    this.buttonText,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(padding: EdgeInsetsGeometry.symmetric(horizontal: 12),child: ListView.separated(
      padding: padding,
      physics: const BouncingScrollPhysics(),
      itemCount: items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 4),
      itemBuilder: (context, index) {
        final vm = items[index];
        return UserCard(
          viewModel: vm,
          isForSelection: isForSelection,
          buttonText: buttonText,
          onButtonTap: onButtonTap != null ? () => onButtonTap!.call(vm) : null,
          onTap: () {
            onCardTap?.call(vm);
            // Modular.to.pushNamed('/base/social/user_profile', arguments: vm);
          },
        );
      },),
    );
  }
}
