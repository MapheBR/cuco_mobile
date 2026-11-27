import 'package:flutter/material.dart';

import '../tokens/app_colors.dart';
import '../tokens/app_radius.dart';
import '../tokens/app_spacing.dart';
import '../tokens/app_typography.dart';

/// Time-clock panel: server time, worked time and shift entry/exit actions.
class AttendanceClock extends StatelessWidget {
  const AttendanceClock({
    required this.clockLabel,
    required this.workedLabel,
    required this.entryLabel,
    required this.onPause,
    required this.onExit,
    super.key,
  });

  /// Server time (not device time), e.g. "10:42".
  final String clockLabel;
  final String workedLabel;
  final String entryLabel;
  final VoidCallback onPause;
  final VoidCallback onExit;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Registro de ponto. $clockLabel. $workedLabel',
      child: Column(
        children: [
          Text('Em turno · Recepção', style: Theme.of(context).textTheme.labelSmall),
          const SizedBox(height: AppSpacing.md),
          Text(
            clockLabel,
            style: AppTypography.displayLarge.copyWith(
              fontSize: 52,
              fontFeatures: AppTypography.tabularFigures,
            ),
          ),
          Text(
            '$entryLabel · $workedLabel',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.location_on, color: Color(0xFF1F7A52), size: 16),
              const SizedBox(width: AppSpacing.xs),
              Text(
                'Local confirmado',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: const Color(0xFF1F7A52),
                    ),
              ),
            ],
          ),
          const Divider(),
          const SizedBox(height: AppSpacing.sm),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Entrada', style: Theme.of(context).textTheme.bodySmall),
              Text(entryLabel, style: Theme.of(context).textTheme.titleSmall),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Pausa (almoço)', style: Theme.of(context).textTheme.bodySmall),
              Text('previsto 12:00', style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: onPause,
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFFB42E2E),
                side: const BorderSide(color: Color(0xFFB42E2E)),
                shape: const RoundedRectangleBorder(borderRadius: AppRadius.mdAll),
              ),
              child: const Text('Registrar pausa'),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: onExit,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.light.accent,
                foregroundColor: AppColors.light.primary,
                shape: const RoundedRectangleBorder(borderRadius: AppRadius.mdAll),
              ),
              child: const Text('Registrar saída'),
            ),
          ),
        ],
      ),
    );
  }
}
