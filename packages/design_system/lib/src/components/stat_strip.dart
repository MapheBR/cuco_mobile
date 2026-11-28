import 'package:flutter/material.dart';

import '../theme/app_semantic_colors.dart';
import '../tokens/app_spacing.dart';
import '../tokens/app_typography.dart';

/// Three inline metrics without an enclosing card.
///
/// Used on the dashboard below the next-shift hero. Deliberately flat: a
/// strip, not three cards inside another card.
class StatStrip extends StatelessWidget {
  const StatStrip({
    required this.total,
    required this.confirmed,
    required this.hours,
    super.key,
  });

  /// Already formatted by the ViewModel.
  final String total;
  final String confirmed;
  final String hours;

  @override
  Widget build(BuildContext context) {
    final semantic = context.semanticColors;
    return Semantics(
      label: 'Total $total, confirmadas $confirmed, horas $hours',
      child: Row(
        children: [
          Expanded(
            child: _Stat(value: total, label: 'escalas', color: null),
          ),
          _divider(semantic),
          Expanded(
            child: _Stat(
              value: confirmed,
              label: 'confirmadas',
              color: semantic.confirmed,
            ),
          ),
          _divider(semantic),
          Expanded(
            child: _Stat(value: hours, label: 'no mês', color: null),
          ),
        ],
      ),
    );
  }

  Widget _divider(AppSemanticColors semantic) {
    return Container(
      width: 1,
      height: 40,
      color: semantic.muted.withValues(alpha: 0.2),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label, required this.color});

  final String value;
  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: AppTypography.headlineMedium.copyWith(
            fontSize: 26,
            color: color ?? theme.colorScheme.onSurface,
            fontFeatures: AppTypography.tabularFigures,
          ),
        ),
        const SizedBox(height: AppSpacing.xxs),
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: context.semanticColors.muted,
          ),
        ),
      ],
    );
  }
}
