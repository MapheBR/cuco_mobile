import 'package:flutter/material.dart';

/// Official CUCO artwork, exported from the brand file.
///
/// Every mark in the app comes from these PNGs so the letterforms and the bird
/// are exactly the ones in the brand sheet — no redrawing, no substitute font.
/// The package prefix is required for assets that live inside a package.
abstract final class CucoBrandAssets {
  static const String _base = 'packages/cuco_design_system/assets/brand';

  /// Full lockup (bird + wordmark) for navy backgrounds.
  static const String logoOnDark = '$_base/cuco_logo_on_dark.png';

  /// Full lockup for light backgrounds: the wordmark turns navy.
  static const String logoOnLight = '$_base/cuco_logo_on_light.png';

  /// Wordmark only, for compact brand labels.
  static const String wordmarkOnDark = '$_base/cuco_wordmark_on_dark.png';
  static const String wordmarkOnLight = '$_base/cuco_wordmark_on_light.png';

  /// Bird only, for icons and tight spaces.
  static const String markOnDark = '$_base/cuco_mark_on_dark.png';
  static const String markOnLight = '$_base/cuco_mark_on_light.png';

  /// Width / height of the full lockup.
  static const double logoAspectRatio = 4.376;

  /// Width / height of the wordmark alone.
  static const double wordmarkAspectRatio = 3.4826;

  /// Width / height of the bird alone.
  static const double markAspectRatio = 1.5087;
}

/// The complete CUCO lockup (bird + wordmark) rendered from the brand file.
///
/// Regra v4: a marca completa aparece na splash e na entrada do app; as telas
/// internas usam apenas [CucoWordmark].
class CucoLogoImage extends StatelessWidget {
  const CucoLogoImage({
    super.key,
    this.width = 240,
    this.onDark = true,
    this.semanticLabel = 'CUCO',
  });

  /// Width of the lockup; the height follows [CucoBrandAssets.logoAspectRatio].
  final double width;

  /// True for navy backgrounds, false for light surfaces.
  final bool onDark;

  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      onDark ? CucoBrandAssets.logoOnDark : CucoBrandAssets.logoOnLight,
      width: width,
      height: width / CucoBrandAssets.logoAspectRatio,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.medium,
      semanticLabel: semanticLabel,
      gaplessPlayback: true,
    );
  }
}

/// The bird alone, without the wordmark.
class CucoMarkImage extends StatelessWidget {
  const CucoMarkImage({
    super.key,
    this.height = 40,
    this.onDark = true,
    this.semanticLabel = 'Pássaro CUCO',
  });

  final double height;
  final bool onDark;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      onDark ? CucoBrandAssets.markOnDark : CucoBrandAssets.markOnLight,
      height: height,
      width: height * CucoBrandAssets.markAspectRatio,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.medium,
      semanticLabel: semanticLabel,
      gaplessPlayback: true,
    );
  }
}
