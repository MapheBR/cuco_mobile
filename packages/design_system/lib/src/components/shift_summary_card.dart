import 'package:flutter/material.dart';

import '../theme/app_semantic_colors.dart';
import '../tokens/app_spacing.dart';
import '../tokens/app_typography.dart';

/// Dashboard summary: total shifts, confirmed shifts and worked hours.
///
/// Numbers arrive as strings so this widget needs no locale or formatting
/// dependency.
class ShiftSummaryCard extends StatelessWidget {
  const ShiftSummaryCard({
    required this.total,
    required this.confirmed,
    required this.hours,
    super.key,
    this.monthLabel,
  });

  final String total;
  final String confirmed;
  final String hours;

  /// E.g. "Novembro 2026".
  final String? monthLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = context.semanticColors.muted;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Minhas escalas',
                  style: theme.textTheme.bodyMedium?.copyWith(color: muted),
                ),
                if (monthLabel != null)
                  Text(
                    monthLabel!,
                    style: theme.textTheme.labelSmall?.copyWith(color: muted),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: _Metric(
                    label: 'Total',
                    value: total,
                    color: theme.colorScheme.primary,
                  ),
                ),
                Expanded(
                  child: _Metric(
                    label: 'Confirmadas',
                    value: confirmed,
                    color: context.semanticColors.confirmed,
                  ),
                ),
                Expanded(
                  child: _Metric(
                    label: 'Horas',
                    value: hours,
                    color: theme.colorScheme.secondary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      label: '$label: $value',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: AppTypography.displayLarge.copyWith(
              fontSize: 28,
              color: color,
              fontFeatures: AppTypography.tabularFigures,
            ),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(
              color: context.semanticColors.muted,
            ),
          ),
        ],
      ),
    );
  }
}
