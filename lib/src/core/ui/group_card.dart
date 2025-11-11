import 'package:flutter/material.dart';

class GroupCardViewModel {
  final String? id;
  final String name;
  final String sport;
  final int members;

  const GroupCardViewModel({
    required this.id,
    required this.name,
    required this.sport,
    required this.members,
  });
}

class GroupCard extends StatelessWidget {
  final GroupCardViewModel viewModel;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry margin;

  const GroupCard({
    super.key,
    required this.viewModel,
    this.onTap,
    this.margin = const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        margin: margin,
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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: theme.colorScheme.primary, width: 2),
                color: Colors.white,
              ),
              child: Icon(
                Icons.group,
                size: 18,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    viewModel.name,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(viewModel.sport, style: theme.textTheme.bodyMedium),
                  const SizedBox(height: 4),
                  Text(
                    'Membros: ${viewModel.members}',
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
