import 'package:flutter/material.dart';

import 'shift_view_data.dart';

/// Horizontal row of filter chips for the dashboard list.
///
/// This is a design-system widget so scenes never duplicate chip styling.
class ShiftFilterBar extends StatelessWidget {
  const ShiftFilterBar({
    required this.selected,
    required this.onChanged,
    super.key,
  });

  final ShiftFilter selected;
  final ValueChanged<ShiftFilter> onChanged;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Filtrar escalas',
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (final filter in ShiftFilter.values)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: FilterChip(
                  key: Key('shift_filter_${filter.name}'),
                  label: Text(filter.label),
                  selected: selected == filter,
                  showCheckmark: false,
                  onSelected: (_) => onChanged(filter),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
