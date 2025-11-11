import 'package:flutter/material.dart';

class ListSelector extends StatefulWidget {
  final Map<String, Widget> builder;
  final ValueChanged<int>? onTabChanged;

  const ListSelector({super.key, required this.builder, this.onTabChanged});

  @override
  State<ListSelector> createState() => _GameListSelectorState();
}

class _GameListSelectorState extends State<ListSelector> {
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
            children: (widget.builder.keys.toList()).asMap().entries.map((
              MapEntry<int, String> entrie,
            ) {
              return Expanded(
                child: _SelectorButton(
                  label: entrie.value,
                  selected: _index == entrie.key,
                  onPressed: () => _goTo(entrie.key),
                ),
              );
            }).toList(),
          ),
        ),

        const SizedBox(height: 4),
        Expanded(
          child: PageView(
            controller: _pageController,
            onPageChanged: (value) => setState(() => _index = value),
            children: widget.builder.values.toList(),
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
