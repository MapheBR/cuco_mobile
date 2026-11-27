import 'package:flutter/material.dart';

import '../tokens/app_colors.dart';
import '../tokens/app_radius.dart';
import '../tokens/app_spacing.dart';
import '../tokens/app_typography.dart';
import 'cuco_flying_bird.dart';
import 'cuco_logo.dart';

/// Navy stage for the login scene: flying mascot on top, light sheet below.
///
/// Both areas are [Flexible], so the stage shrinks (and the mascot scales down
/// via [FittedBox]) when the keyboard opens or the viewport is short. This is
/// what keeps the Column from overflowing on small phones and web windows.
class AuthBackdrop extends StatelessWidget {
  const AuthBackdrop({
    required this.child,
    super.key,
    this.isFlying = true,
    this.birdKey,
    this.logoKey,
  });

  /// The form rendered inside the bottom sheet.
  final Widget child;

  /// Stops the mascot animation for reduced-motion states.
  final bool isFlying;

  /// Keys let scenes keep stable widget-test anchors.
  final Key? birdKey;
  final Key? logoKey;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.light.primary,
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final stageWidth =
                constraints.maxWidth.isFinite ? constraints.maxWidth : 320.0;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Flexible(
                  flex: 3,
                  fit: FlexFit.loose,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.center,
                    child: SizedBox(
                      width: stageWidth,
                      height: 208,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          CucoFlyingBird(
                            key: birdKey,
                            size: 150,
                            isFlying: isFlying,
                            onDark: true,
                          ),
                          Positioned(
                            bottom: 0,
                            child: CucoLogo(
                              key: logoKey,
                              size: 46,
                              showWordmark: false,
                              onDark: true,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Flexible(
                  flex: 7,
                  fit: FlexFit.tight,
                  child: Material(
                    color: Theme.of(context).colorScheme.surface,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(AppRadius.xl),
                    ),
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.lg,
                        AppSpacing.xl,
                        AppSpacing.lg,
                        AppSpacing.xl,
                      ),
                      child: child,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Headline used above the login form. Kept in the design system so scenes
/// never invent their own type treatment.
class AuthHeadline extends StatelessWidget {
  const AuthHeadline({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Seu turno começa aqui.', style: AppTypography.headlineMedium),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'Entre para ver suas escalas e confirmar seu próximo turno.',
          style: AppTypography.bodyMedium.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
