import 'package:flutter/material.dart';

import '../tokens/app_colors.dart';
import '../tokens/app_radius.dart';
import '../tokens/app_shadows.dart';
import '../tokens/app_spacing.dart';
import '../tokens/app_typography.dart';
import 'cuco_wordmark.dart';
import 'shift_status_chip.dart';
import 'shift_view_data.dart';

/// The single elevated surface of the dashboard: the next shift.
///
/// Deliberately not a Card inside another Card. The big day number and the
/// tabular time range are the anchor; everything else stays quiet.
class NextShiftHero extends StatelessWidget {
  const NextShiftHero({
    required this.shift,
    required this.dayLabel,
    required this.dateLabel,
    super.key,
    this.onTap,
  });

  final ShiftViewData shift;

  /// E.g. "28".
  final String dayLabel;

  /// E.g. "quinta, novembro".
  final String dateLabel;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: onTap != null,
      enabled: onTap != null,
      label: 'Próximo turno: ${shift.title}, $dateLabel, ${shift.timeLabel}',
      child: Material(
        color: AppColors.light.primary,
        borderRadius: AppRadius.xlAll,
        elevation: 0,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadius.xlAll,
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: AppRadius.xlAll,
              boxShadow: AppShadow.soft,
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          'Próximo turno',
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.labelLarge.copyWith(
                            color: Colors.white.withValues(alpha: 0.85),
                          ),
                        ),
                      ),
                      const Flexible(
                        child: CucoWordmark(fontSize: 13, onDark: true),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        dayLabel,
                        style: AppTypography.displayLarge.copyWith(
                          color: Colors.white,
                          fontFeatures: AppTypography.tabularFigures,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                dateLabel,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.bodyMedium.copyWith(
                                  color: Colors.white.withValues(alpha: 0.85),
                                ),
                              ),
                              Text(
                                shift.sector,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.titleMedium.copyWith(
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    shift.timeLabel,
                    style: AppTypography.titleLarge.copyWith(
                      color: AppColors.light.accent,
                      fontFeatures: AppTypography.tabularFigures,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    shift.title,
                    style: AppTypography.bodyMedium.copyWith(
                      color: Colors.white.withValues(alpha: 0.85),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  ShiftStatusChip(
                    status: shift.status,
                    label: shift.statusLabel,
                    compact: true,
                    onDark: true,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
