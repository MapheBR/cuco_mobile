import 'package:flutter/material.dart';

import '../theme/app_semantic_colors.dart';
import '../tokens/app_radius.dart';
import '../tokens/app_spacing.dart';
import 'shift_status_chip.dart';
import 'shift_view_data.dart';

/// Compact card used by the "Minhas escalas" list, grouped by week.
class ShiftListCard extends StatelessWidget {
  const ShiftListCard({
    required this.shift,
    super.key,
    this.onTap,
  });

  final ShiftViewData shift;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      button: onTap != null,
      label: '${shift.title}, ${shift.dateLabel}, ${shift.timeLabel}',
      child: Card(
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadius.lgAll,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(shift.title, style: theme.textTheme.titleSmall),
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        '${shift.dateLabel}\n${shift.timeLabel}',
                        maxLines: 2,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: context.semanticColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                ShiftStatusChip(
                  status: shift.status,
                  label: shift.statusLabel,
                  compact: true,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
