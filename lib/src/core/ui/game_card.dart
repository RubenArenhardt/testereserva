import 'package:flutter/material.dart';

class GameCardViewModel {
  final String id;
  final String name;
  final String location;
  final DateTime date;
  final int players;

  const GameCardViewModel({
    required this.id,
    required this.name,
    required this.location,
    required this.date,
    required this.players,
  });
}

class GameCard extends StatelessWidget {
  final GameCardViewModel viewModel;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry margin;

  const GameCard({
    super.key,
    required this.viewModel,
    this.onTap,
    this.margin = const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
  });

  String _formatDate(DateTime d) {
    final day = d.day.toString().padLeft(2, '0');
    final month = d.month.toString().padLeft(2, '0');
    final year = d.year.toString();
    final hour = d.hour.toString().padLeft(2, '0');
    final minute = d.minute.toString().padLeft(2, '0');
    return '$day/$month/$year • $hour:$minute';
  }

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
                Icons.sports_soccer,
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
                  Text(viewModel.location, style: theme.textTheme.bodyMedium),
                  const SizedBox(height: 2),
                  Text(
                    _formatDate(viewModel.date),
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Jogadores: ${viewModel.players}',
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
