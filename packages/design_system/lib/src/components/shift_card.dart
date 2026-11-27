import 'package:flutter/material.dart';

import '../theme/app_semantic_colors.dart';
import '../tokens/app_radius.dart';
import '../tokens/app_spacing.dart';
import 'shift_status_chip.dart';
import 'shift_view_data.dart';

/// One shift row used by the dashboard list and the search results.
///
/// All strings arrive formatted from the ViewModel. Taps are forwarded via
/// [onTap]; a null callback renders the card disabled.
class ShiftCard extends StatelessWidget {
  const ShiftCard({required this.shift, super.key, this.onTap});

  final ShiftViewData shift;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = switch (shift.status) {
      ShiftStatus.confirmed => context.semanticColors.confirmed,
      ShiftStatus.pending => context.semanticColors.pending,
      ShiftStatus.cancelled => context.semanticColors.cancelled,
    };

    return Semantics(
      button: onTap != null,
      enabled: onTap != null,
      label: '${shift.title}, ${shift.dateLabel}, ${shift.statusLabel}',
      child: Card(
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadius.lgAll,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.14),
                    borderRadius: AppRadius.mdAll,
                  ),
                  child: Icon(Icons.schedule, color: color, size: 22),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        shift.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall,
                      ),
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        '${shift.sector} · ${shift.dateLabel}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: context.semanticColors.muted,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        shift.timeLabel,
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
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
