import 'package:flutter/material.dart';

import '../theme/app_semantic_colors.dart';
import '../tokens/app_radius.dart';
import '../tokens/app_spacing.dart';
import 'shift_view_data.dart';

/// Small pill with the color and label of a shift status.
///
/// States: confirmed (green), pending (orange) and cancelled (red). The
/// [label] is always supplied by the caller so the design system stays free
/// of domain formatting rules.
class ShiftStatusChip extends StatelessWidget {
  const ShiftStatusChip({
    required this.status,
    required this.label,
    super.key,
    this.compact = false,
  });

  final ShiftStatus status;
  final String label;

  /// Reduces horizontal padding for dense lists.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final semantic = context.semanticColors;
    final color = switch (status) {
      ShiftStatus.confirmed => semantic.confirmed,
      ShiftStatus.pending => semantic.pending,
      ShiftStatus.cancelled => semantic.cancelled,
    };

    return Semantics(
      label: 'Status: $label',
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? AppSpacing.sm : AppSpacing.md,
          vertical: AppSpacing.xs,
        ),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.14),
          borderRadius: AppRadius.pillAll,
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(color: color),
        ),
      ),
    );
  }
}
