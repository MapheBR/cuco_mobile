import 'package:flutter/material.dart';

/// Restrained elevation tokens.
///
/// Shadows are used only where depth carries meaning (the next-shift hero and
/// the login sheet). Everything else separates with borders or rules.
abstract final class AppShadow {
  /// Soft navy-tinted lift for one primary surface per screen.
  static const List<BoxShadow> soft = <BoxShadow>[
    BoxShadow(
      color: Color(0x1A0B1B3D),
      blurRadius: 18,
      offset: Offset(0, 6),
    ),
  ];
}
