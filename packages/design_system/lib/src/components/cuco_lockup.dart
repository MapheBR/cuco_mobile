import 'package:flutter/material.dart';

import 'cuco_logo_image.dart';

/// Complete CUCO lockup: the bird plus the wordmark.
///
/// Uso exclusivo na splash e na entrada do app (regra v4). A arte é o arquivo
/// oficial da marca, então o pássaro e as letras são sempre os mesmos.
class CucoLockup extends StatelessWidget {
  const CucoLockup({
    super.key,
    this.width = 260,
    this.onDark = true,
  });

  /// Total width of the horizontal lockup.
  final double width;

  /// True for navy backgrounds, false for light surfaces.
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    return CucoLogoImage(width: width, onDark: onDark);
  }
}
