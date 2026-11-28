import 'package:flutter/material.dart';

import '../tokens/app_colors.dart';
import '../tokens/app_typography.dart';
import 'cuco_lockup_float.dart';
import 'gap.dart';

/// Splash screen of the CUCO app — identidade minimalista v4.
///
/// The complete lockup (bird + wordmark) appears only here, floating gently
/// while the session is checked. [progress] drives the orange loading rule.
class CucoSplash extends StatelessWidget {
  const CucoSplash({
    super.key,
    required this.progress,
    this.isFloating = true,
    this.message = 'Preparando sua próxima escala',
  });

  final double progress;

  /// Disable for reduced-motion states and widget tests.
  final bool isFloating;

  final String message;

  @override
  Widget build(BuildContext context) {
    final fraction = progress.clamp(0.0, 1.0).toDouble();
    // Material (not ColoredBox): without it the texts inherit Flutter's
    // DefaultTextStyle.fallback(), which paints the yellow double underline
    // of missing-style errors.
    return Material(
      color: AppColors.light.primary,
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CucoLockupFloat(
                  key: const Key('splash_lockup'),
                  width: 260,
                  isFloating: isFloating,
                ),
                const Gap.lg(),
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
                        Container(color: Colors.white.withValues(alpha: 0.2)),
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
