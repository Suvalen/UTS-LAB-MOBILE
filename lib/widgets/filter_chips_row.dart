import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/weather_provider.dart';

/// Horizontal row of filter chips tied to [filterProvider].
class FilterChipsRow extends ConsumerWidget {
  const FilterChipsRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(filterProvider);

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        children: WeatherFilter.values.map((f) {
          final isSelected = f == selected;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              selected: isSelected,
              label: Text(_label(f)),
              avatar: Icon(_icon(f), size: 18),
              onSelected: (_) =>
                  ref.read(filterProvider.notifier).state = f,
            ),
          );
        }).toList(),
      ),
    );
  }

  String _label(WeatherFilter f) => switch (f) {
        WeatherFilter.all => 'Semua',
        WeatherFilter.warm => 'Panas (>25°)',
        WeatherFilter.cold => 'Sejuk (≤25°)',
        WeatherFilter.rainy => 'Hujan',
      };

  IconData _icon(WeatherFilter f) => switch (f) {
        WeatherFilter.all => Icons.list,
        WeatherFilter.warm => Icons.wb_sunny,
        WeatherFilter.cold => Icons.ac_unit,
        WeatherFilter.rainy => Icons.umbrella,
      };
}
