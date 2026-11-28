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
    this.locationLabel = 'Local confirmado',
    this.breakLabel = 'previsto 12:00',
  });

  /// Server time (not device time), e.g. "10:42".
  final String clockLabel;
  final String workedLabel;
  final String entryLabel;
  final String locationLabel;
  final String breakLabel;
  final VoidCallback onPause;
  final VoidCallback onExit;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Registro de ponto. $clockLabel. $workedLabel',
      child: Column(
        children: [
          Text('Em turno', style: Theme.of(context).textTheme.labelSmall),
          const SizedBox(height: AppSpacing.md),
          Text(
            clockLabel,
            style: AppTypography.displayLarge.copyWith(
              fontSize: 52,
              fontFeatures: AppTypography.tabularFigures,
            ),
          ),
          Text(
            entryLabel,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          Text(
            workedLabel,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.location_on,
                color: AppColors.light.confirmed,
                size: 16,
              ),
              const SizedBox(width: AppSpacing.xs),
              Text(
                locationLabel,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: AppColors.light.confirmed,
                    ),
              ),
            ],
          ),
          const Divider(),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Flexible(
                child: Text(
                  'Entrada',
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Flexible(
                child: Text(
                  entryLabel,
                  textAlign: TextAlign.end,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Flexible(
                child: Text(
                  'Pausa (almoço)',
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Flexible(
                child: Text(
                  breakLabel,
                  textAlign: TextAlign.end,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: onPause,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.light.cancelled,
                side: BorderSide(color: AppColors.light.cancelled),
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
