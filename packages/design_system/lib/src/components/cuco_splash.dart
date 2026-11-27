import 'package:flutter/material.dart';

import '../tokens/app_colors.dart';
import '../tokens/app_typography.dart';
import 'cuco_flying_bird.dart';
import 'cuco_logo.dart';
import 'gap.dart';

/// Splash screen of the CUCO app: the flying mascot and the wordmark share
/// the stage for the one orchestrated entrance moment of the product.
///
/// [progress] drives the orange loading rule (0..1). The View supplies it
/// from a tween; the design system never owns timers or navigation.
class CucoSplash extends StatelessWidget {
  const CucoSplash({
    super.key,
    required this.progress,
    this.isFlying = true,
    this.message = 'Preparando sua próxima escala',
  });

  final double progress;

  /// Set to false for reduced-motion states and widget tests.
  final bool isFlying;

  final String message;

  @override
  Widget build(BuildContext context) {
    final fraction = progress.clamp(0.0, 1.0).toDouble();
    return ColoredBox(
      color: AppColors.light.primary,
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CucoFlyingBird(
                  key: const Key('splash_bird'),
                  size: 190,
                  isFlying: isFlying,
                  onDark: true,
                ),
                const Gap.lg(),
                const CucoLogo(
                  key: Key('splash_logo'),
                  size: 96,
                  onDark: true,
                ),
                const Gap.md(),
                Text(
                  'Gestão de escalas',
                  style: AppTypography.bodyMedium.copyWith(
                    color: Colors.white.withValues(alpha: 0.75),
                  ),
                ),
                const Gap.xxl(),
                SizedBox(
                  width: 168,
                  height: 4,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: Stack(
                      children: [
                        Container(
                          color: Colors.white.withValues(alpha: 0.2),
                        ),
                        FractionallySizedBox(
                          widthFactor: fraction,
                          child: Container(color: AppColors.light.accent),
                        ),
                      ],
                    ),
                  ),
                ),
                const Gap.md(),
                Text(
                  message,
                  style: AppTypography.labelSmall.copyWith(
                    color: Colors.white.withValues(alpha: 0.6),
                    letterSpacing: 0,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
