import 'package:flutter/material.dart';
import 'filter_sheet.dart';

class SearchBarWithFilter extends StatelessWidget {
  final TextEditingController? controller;
  final String hintText;
  final ValueChanged<String>? onChanged;
  final FilterOptions currentFilters;
  final ValueChanged<FilterOptions>? onFilterApplied;
  final Color? backgroundColor;

  const SearchBarWithFilter({
    super.key,
    this.controller,
    this.hintText = 'Pesquisar jogos...',
    this.onChanged,
    this.currentFilters = const FilterOptions(),
    this.onFilterApplied,
    this.backgroundColor,
  });

  Future<void> _openFilters(BuildContext context) async {
    final result = await showModalBottomSheet<FilterOptions>(
      context: context,
      isScrollControlled: true,
      builder: (context) => GameFilterSheet(initialOptions: currentFilters),
    );
    if (result != null) {
      onFilterApplied?.call(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      color: backgroundColor,
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              decoration: InputDecoration(
                hintText: hintText,
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          InkWell(
            onTap: () => _openFilters(context),
            borderRadius: BorderRadius.circular(12),
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha(15),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: Icon(Icons.filter_list, color: theme.primaryColor),
            ),
          ),
        ],
      ),
    );
  }
}