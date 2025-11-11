import 'package:flutter/material.dart';

enum Gender { mixed, men, women }

class FilterOptions {
  final String sport;
  final Gender gender;
  final int minAge;
  final int maxAge;

  const FilterOptions({
    this.sport = 'Todos',
    this.gender = Gender.mixed,
    this.minAge = 6,
    this.maxAge = 100,
  });

  FilterOptions copyWith({
    String? sport,
    Gender? gender,
    int? minAge,
    int? maxAge,
  }) {
    return FilterOptions(
      sport: sport ?? this.sport,
      gender: gender ?? this.gender,
      minAge: minAge ?? this.minAge,
      maxAge: maxAge ?? this.maxAge,
    );
  }
}

class GameFilterSheet extends StatefulWidget {
  final FilterOptions initialOptions;

  const GameFilterSheet({super.key, this.initialOptions = const FilterOptions()});

  @override
  State<GameFilterSheet> createState() => _GameFilterSheetState();
}

class _GameFilterSheetState extends State<GameFilterSheet> {
  static const List<String> sports = <String>['Todos', 'Futebol', 'Basquete', 'Vôlei', 'Tênis'];
  static const double _sliderMin = 6;
  static const double _sliderMax = 100;

  late String _sport;
  late Gender _gender;
  late RangeValues _ageRange;

  @override
  void initState() {
    super.initState();
    _sport = widget.initialOptions.sport;
    _gender = widget.initialOptions.gender;
    final start = widget.initialOptions.minAge.toDouble().clamp(_sliderMin, _sliderMax);
    final end = widget.initialOptions.maxAge.toDouble().clamp(start, _sliderMax);
    _ageRange = RangeValues(start, end);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text(
                  'Filtros',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Refine sua busca de jogos',
              style: theme.textTheme.bodyMedium?.copyWith(color: theme.hintColor),
            ),
            const SizedBox(height: 16),
            Text('Esporte', style: theme.textTheme.titleSmall),
            const SizedBox(height: 4),
            DropdownButtonFormField<String>(
              initialValue: _sport,
              items: sports
                  .map((s) => DropdownMenuItem<String>(value: s, child: Text(s)))
                  .toList(),
              onChanged: (v) => setState(() => _sport = v ?? _sport),
              decoration: const InputDecoration(
                isDense: true,
                border: OutlineInputBorder(borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 16),
            Text('Gênero', style: theme.textTheme.titleSmall),
            const SizedBox(height: 4),
            RadioGroup<Gender>(
              groupValue: _gender,
              onChanged: (g) => setState(() => _gender = g ?? _gender),
              child: Column(
                children: const [
                  RadioListTile<Gender>(
                    contentPadding: EdgeInsets.zero,
                    title: Text('Misto'),
                    value: Gender.mixed,
                  ),
                  RadioListTile<Gender>(
                    contentPadding: EdgeInsets.zero,
                    title: Text('Só Homens'),
                    value: Gender.men,
                  ),
                  RadioListTile<Gender>(
                    contentPadding: EdgeInsets.zero,
                    title: Text('Só Mulheres'),
                    value: Gender.women,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Faixa Etária: ${_ageRange.start.round()} - ${_ageRange.end.round()} anos',
              style: theme.textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            RangeSlider(
              min: _sliderMin,
              max: _sliderMax,
              divisions: (_sliderMax - _sliderMin).toInt(),
              values: _ageRange,
              onChanged: (v) {
                final start = v.start.clamp(_sliderMin, _sliderMax);
                final end = v.end.clamp(start, _sliderMax);
                setState(() => _ageRange = RangeValues(start, end));
              },
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                onPressed: () {
                  final selected = FilterOptions(
                    sport: _sport,
                    gender: _gender,
                    minAge: _ageRange.start.round(),
                    maxAge: _ageRange.end.round(),
                  );
                  Navigator.of(context).pop(selected);
                },
                child: const Text('Aplicar Filtros'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}