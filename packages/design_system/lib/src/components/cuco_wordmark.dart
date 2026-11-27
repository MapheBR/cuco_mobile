import 'package:flutter/material.dart';

import '../tokens/app_colors.dart';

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
    return Semantics(
      label: 'CUCO',
      child: Text(
        'CUCO',
        style: TextStyle(
          fontFamily: 'Arial Rounded MT Bold',
          fontSize: fontSize,
          fontWeight: FontWeight.w900,
          letterSpacing: fontSize * 0.06,
          color: resolved,
          height: 1,
        ),
      ),
    );
  }
}
