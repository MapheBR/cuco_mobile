import 'package:flutter/material.dart';

import '../tokens/app_colors.dart';
import '../tokens/app_typography.dart';

/// The CUCO name only — no mascot.
///
/// Regra de marca v4: fora da splash, a identificação visual é somente o
/// nome CUCO. Tipografia arredondada, peso forte e espaçamento discreto.
class CucoWordmark extends StatelessWidget {
  const CucoWordmark({
    super.key,
    this.fontSize = 24,
    this.onDark = false,
    this.color,
  });

  final double fontSize;
  final bool onDark;

  /// Optional override; defaults to navy on light and white on dark.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final resolved =
        color ?? (onDark ? Colors.white : AppColors.light.primary);
    // Plain Text is already announced by screen readers. Wrapping it in an
    // extra Semantics node makes it focusable on Flutter Web and draws the
    // yellow focus underline over the wordmark.
    return Text(
      'CUCO',
      style: AppTypography.titleLarge.copyWith(
        fontSize: fontSize,
        fontWeight: FontWeight.w900,
        letterSpacing: fontSize * 0.06,
        color: resolved,
        height: 1,
      ),
    );
  }
}
