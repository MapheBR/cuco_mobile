import 'package:flutter/material.dart';

import '../tokens/app_radius.dart';
import '../tokens/app_spacing.dart';

/// Loading state shaped like the dashboard content.
class SkeletonView extends StatelessWidget {
  const SkeletonView({super.key});

  @override
  Widget build(BuildContext context) {
    final base = Theme.of(context).colorScheme.surfaceContainerHighest;
    return Semantics(
      label: 'Carregando suas escalas',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: 150,
            decoration: _box(base, BorderRadius.circular(AppRadius.xl)),
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 36,
                  decoration: _box(base, AppRadius.pillAll),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Container(
                  height: 36,
                  decoration: _box(base, AppRadius.pillAll),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          _CardSkeleton(base: base, width: 0.45),
          const SizedBox(height: AppSpacing.sm),
          _CardSkeleton(base: base, width: 0.55),
        ],
      ),
    );
  }

  BoxDecoration _box(Color color, BorderRadius radius) =>
      BoxDecoration(color: color, borderRadius: radius);
}

class _CardSkeleton extends StatelessWidget {
  const _CardSkeleton({required this.base, required this.width});

  final Color base;
  final double width;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: MediaQuery.sizeOf(context).width * width,
              height: 14,
              decoration: BoxDecoration(
                color: base,
                borderRadius: AppRadius.smAll,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Container(
              width: 80,
              height: 12,
              decoration: BoxDecoration(
                color: base,
                borderRadius: AppRadius.smAll,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
