import 'package:flutter/material.dart';

import '../theme/app_semantic_colors.dart';
import '../tokens/app_colors.dart';
import '../tokens/app_radius.dart';
import '../tokens/app_spacing.dart';
import 'shift_view_data.dart';

/// Small pill with the color and label of a shift status.
///
/// Text colors are chosen for contrast (AA): dark ink on light tints,
/// light ink on the navy hero via [onDark].
class ShiftStatusChip extends StatelessWidget {
  const ShiftStatusChip({
    required this.status,
    required this.label,
    super.key,
    this.compact = false,
    this.onDark = false,
  });

  final ShiftStatus status;
  final String label;
  final bool compact;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final semantic = context.semanticColors;
    final color = switch (status) {
      ShiftStatus.confirmed => semantic.confirmed,
      ShiftStatus.pending => semantic.pending,
      ShiftStatus.cancelled => semantic.cancelled,
    };
    final textColor = _textColor(status, onDark);

    return Semantics(
      label: 'Status: $label',
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? AppSpacing.sm : AppSpacing.md,
          vertical: AppSpacing.xs,
        ),
        decoration: BoxDecoration(
          color: onDark
              ? color.withValues(alpha: 0.22)
              : color.withValues(alpha: 0.14),
          borderRadius: AppRadius.pillAll,
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: textColor,
                fontWeight: FontWeight.w700,
              ),
        ),
      ),
    );
  }

  Color _textColor(ShiftStatus status, bool onDark) {
    if (onDark) {
      return switch (status) {
        ShiftStatus.confirmed => const Color(0xFF9EE6C0),
        ShiftStatus.pending => const Color(0xFFFFB877),
        ShiftStatus.cancelled => const Color(0xFFE88383),
      };
    }
    return switch (status) {
      ShiftStatus.confirmed => AppColors.light.confirmed,
      ShiftStatus.pending => AppColors.light.onAccentContainer,
      ShiftStatus.cancelled => AppColors.light.cancelled,
    };
  }
}
