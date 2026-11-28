import 'package:flutter/material.dart';

import '../tokens/app_colors.dart';
import '../tokens/app_spacing.dart';
import 'shift_view_data.dart';

/// Monthly calendar with shift markers: green confirmed, orange pending,
/// navy swap in progress. Tapping a day selects it.
class ShiftCalendar extends StatelessWidget {
  const ShiftCalendar({
    required this.year,
    required this.month,
    required this.markers,
    required this.selectedDay,
    required this.onDaySelected,
    super.key,
  });

  final int year;
  final int month;
  final Map<int, ShiftStatus> markers;
  final int selectedDay;
  final ValueChanged<int> onDaySelected;

  @override
  Widget build(BuildContext context) {
    final first = DateTime(year, month, 1);
    final daysInMonth = DateTime(year, month + 1, 0).day;
    final offset = first.weekday % 7;
    final theme = Theme.of(context);

    return Column(
      children: [
        Row(
          children: [
            for (final label in ['D', 'S', 'T', 'Q', 'Q', 'S', 'S'])
              Expanded(
                child: Center(
                  child: Text(label, style: const TextStyle(fontSize: 11)),
                ),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        for (var week = 0; week < 6; week++)
          Row(
            children: [
              for (var col = 0; col < 7; col++)
                Expanded(
                  child: _DayCell(
                    day: week * 7 + col - offset + 1,
                    daysInMonth: daysInMonth,
                    status: markers[week * 7 + col - offset + 1],
                    selected: week * 7 + col - offset + 1 == selectedDay,
                    onTap: onDaySelected,
                    textStyle: theme.textTheme.bodySmall,
                  ),
                ),
            ],
          ),
      ],
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.daysInMonth,
    required this.status,
    required this.selected,
    required this.onTap,
    required this.textStyle,
  });

  final int day;
  final int daysInMonth;
  final ShiftStatus? status;
  final bool selected;
  final ValueChanged<int> onTap;
  final TextStyle? textStyle;

  @override
  Widget build(BuildContext context) {
    if (day < 1 || day > daysInMonth) return const SizedBox(height: 44);

    final color = switch (status) {
      ShiftStatus.confirmed => AppColors.light.confirmed,
      ShiftStatus.pending => AppColors.light.accent,
      ShiftStatus.cancelled => AppColors.light.cancelled,
      null => null,
    };

    return Semantics(
      button: true,
      label: 'Dia $day${status == null ? '' : ', com escala'}',
      child: InkWell(
        onTap: () => onTap(day),
        borderRadius: BorderRadius.circular(999),
        child: SizedBox(
          height: 44,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 30,
                height: 30,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: selected
                      ? AppColors.light.primary
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '$day',
                  style: textStyle?.copyWith(
                    color: selected ? AppColors.light.onPrimary : null,
                    fontWeight: selected ? FontWeight.w700 : null,
                  ),
                ),
              ),
              if (color != null)
                Container(
                  width: 5,
                  height: 5,
                  margin: const EdgeInsets.only(top: 2),
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
