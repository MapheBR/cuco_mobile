import 'package:flutter/material.dart';

import 'cuco_logo_image.dart';

/// The CUCO name only — no bird.
///
/// Regra de marca v4: fora da splash e da entrada, a identificação visual é
/// somente o nome CUCO. A arte vem do arquivo da marca (letras arredondadas
/// minúsculas), então a tipografia não depende de fonte instalada no aparelho.
class CucoWordmark extends StatelessWidget {
  const CucoWordmark({
    super.key,
    this.fontSize = 24,
    this.onDark = false,
    this.semanticLabel = 'CUCO',
  });

  /// Cap height of the wordmark in logical pixels.
  final double fontSize;

  /// True for navy backgrounds, false for light surfaces.
  final bool onDark;

  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      onDark
          ? CucoBrandAssets.wordmarkOnDark
          : CucoBrandAssets.wordmarkOnLight,
      height: fontSize,
      width: fontSize * CucoBrandAssets.wordmarkAspectRatio,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.medium,
      semanticLabel: semanticLabel,
      gaplessPlayback: true,
    );
  }
}
