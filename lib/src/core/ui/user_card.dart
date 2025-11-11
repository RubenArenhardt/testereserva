import 'package:flutter/material.dart';

class UserCardViewModel {
  final String id;
  final String name;
  final DateTime birthDate;
  final String gender;

  UserCardViewModel({
    required this.id,
    required this.name,
    required this.birthDate,
    required this.gender,
  });

  int getAge() {
    return DateTime.now().year - birthDate.year;
  }
}

class UserCard extends StatelessWidget {
  final UserCardViewModel viewModel;
  final VoidCallback? onTap;
  final VoidCallback? onButtonTap;
  final bool isForSelection;
  final Icon? iconeBotao;
  final String? buttonText;

  const UserCard({
    super.key,
    required this.viewModel,
    this.onTap,
    this.onButtonTap,
    this.isForSelection = false,
    this.iconeBotao,
    this.buttonText,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(20),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
          border: Border.all(width: 1.2),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  viewModel.name,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${viewModel.getAge()} anos',
                  style: theme.textTheme.bodyMedium,
                ),
              ],
            ),
            if (buttonText != null)
              ElevatedButton(onPressed: onButtonTap, child: Text(buttonText!))
            else if (isForSelection)
              _ToggleButton(
                onPressed: onButtonTap ?? () {},
                icon: Icons.add,
                message: 'adicionar',
              )
            else if (onButtonTap != null)
              _ToggleButton(onPressed: onButtonTap!)
            else
              const SizedBox.shrink(),
          ],
        ),
      ),
    );
  }
}

class _ToggleButton extends StatelessWidget {
  final VoidCallback onPressed;
  final IconData icon;
  final String message;

  const _ToggleButton({
    required this.onPressed,
    this.icon = Icons.change_circle,
    this.message = 'alterar',
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Tooltip(
      message: message,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(16)),
          child: Icon(icon, color: theme.colorScheme.primary, size: 22),
        ),
      ),
    );
  }
}
