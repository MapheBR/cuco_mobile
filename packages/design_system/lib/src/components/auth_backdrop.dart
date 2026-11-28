import 'package:flutter/material.dart';

import '../tokens/app_colors.dart';
import '../tokens/app_radius.dart';
import '../tokens/app_spacing.dart';
import '../tokens/app_typography.dart';
import 'cuco_logo_image.dart';

/// Navy stage for the login scene: a quiet wordmark on top, light sheet below.
///
/// The flying mascot lives only in the splash now — this screen keeps a
/// single calm brand mark so the form is the first thing to read. Both areas
/// are [Flexible], so nothing overflows when the keyboard opens.
class AuthBackdrop extends StatelessWidget {
  const AuthBackdrop({
    required this.child,
    super.key,
    this.logoKey,
  });

  /// The form rendered inside the bottom sheet.
  final Widget child;

  /// Stable key for widget tests.
  final Key? logoKey;

  @override
  Widget build(BuildContext context) {
    // Material (not ColoredBox): a bare ColoredBox leaves the header texts
    // without a DefaultTextStyle, so Flutter paints the yellow double
    // underline of DefaultTextStyle.fallback() under every word.
    return Material(
      color: AppColors.light.primary,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Flexible(
              flex: 2,
              fit: FlexFit.loose,
              child: Center(
                child: CucoLogoImage(
                  key: logoKey,
                  width: 168,
                  onDark: true,
                ),
              ),
            ),
            Flexible(
              flex: 8,
              fit: FlexFit.tight,
              child: Material(
                color: AppColors.light.surface,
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
