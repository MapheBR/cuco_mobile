import 'package:flutter/material.dart';

import '../theme/app_semantic_colors.dart';
import '../tokens/app_radius.dart';
import '../tokens/app_spacing.dart';

/// Card that tracks a shift swap request.
class SwapCard extends StatelessWidget {
  const SwapCard({
    required this.title,
    required this.statusLabel,
    required this.subtitle,
    super.key,
    this.status = SwapStatus.awaiting,
    this.onTap,
    this.onCancel,
  });

  final String title;
  final String statusLabel;
  final String subtitle;
  final SwapStatus status;
  final VoidCallback? onTap;
  final VoidCallback? onCancel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = switch (status) {
      SwapStatus.awaiting => theme.colorScheme.primary,
      SwapStatus.approved => context.semanticColors.confirmed,
      SwapStatus.rejected => context.semanticColors.cancelled,
    };

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.lgAll,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(title, style: theme.textTheme.titleSmall),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: AppSpacing.xxs,
                    ),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.14),
                      borderRadius: AppRadius.pillAll,
                    ),
                    child: Text(
                      statusLabel,
                      style: theme.textTheme.labelSmall?.copyWith(color: color),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                subtitle,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: context.semanticColors.muted,
                ),
              ),
              if (onCancel != null) ...[
                const SizedBox(height: AppSpacing.md),
                AppButtonLikeCancel(onTap: onCancel!),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Visual status of a swap request inside the design system.
enum SwapStatus { awaiting, approved, rejected }

class AppButtonLikeCancel extends StatelessWidget {
  const AppButtonLikeCancel({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      height: 44,
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          foregroundColor: theme.colorScheme.error,
          side: BorderSide(color: theme.colorScheme.error),
          shape: const RoundedRectangleBorder(borderRadius: AppRadius.mdAll),
        ),
        child: const Text('Cancelar'),
      ),
    );
  }
}
