import 'package:flutter/material.dart';

import '../theme/app_semantic_colors.dart';
import '../tokens/app_radius.dart';
import '../tokens/app_spacing.dart';
import '../tokens/app_typography.dart';
import 'shift_status_chip.dart';
import 'shift_view_data.dart';

/// A shift rendered as a row of a vertical timeline.
///
/// The start time is the anchor (tabular figures), a colored rule connects
/// consecutive shifts and the marker carries the status color. This replaces
/// the uniform "card stack" with a scannable schedule column.
class ShiftTimelineTile extends StatelessWidget {
  const ShiftTimelineTile({
    required this.shift,
    super.key,
    this.onTap,
    this.isLast = false,
  });

  final ShiftViewData shift;
  final VoidCallback? onTap;

  /// Hides the connecting rule on the final row.
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = switch (shift.status) {
      ShiftStatus.confirmed => context.semanticColors.confirmed,
      ShiftStatus.pending => context.semanticColors.pending,
      ShiftStatus.cancelled => context.semanticColors.cancelled,
    };
    final times = shift.timeLabel.split(' – ');
    final start = times.isEmpty ? '' : times.first;
    final end = times.length > 1 ? times.last : '';

    return Semantics(
      button: onTap != null,
      enabled: onTap != null,
      label: '$start às $end, ${shift.title}, ${shift.statusLabel}',
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.mdAll,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 62,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      start,
                      style: AppTypography.titleMedium.copyWith(
                        fontFeatures: AppTypography.tabularFigures,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      end,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: context.semanticColors.muted,
                        fontFeatures: AppTypography.tabularFigures,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(
                width: 28,
                height: 68,
                child: Stack(
                  alignment: Alignment.topCenter,
                  children: [
                    if (!isLast)
                      Positioned.fill(
                        top: 14,
                        child: Center(
                          child: Container(
                            width: 2,
                            color: color.withValues(alpha: 0.28),
                          ),
                        ),
                      ),
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: theme.colorScheme.surface,
                          width: 3,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      shift.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall,
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      shift.sector,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: context.semanticColors.muted,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    ShiftStatusChip(
                      status: shift.status,
                      label: shift.statusLabel,
                      compact: true,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
