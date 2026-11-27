import 'package:flutter/material.dart';

import '../tokens/app_colors.dart';

/// Colors that carry meaning in the shift-management app and have no slot in
/// [ColorScheme]: confirmed, pending, cancelled and warning.
///
/// Registered as a [ThemeExtension] so widgets read them with
/// `context.semanticColors`.
class AppSemanticColors extends ThemeExtension<AppSemanticColors> {
  const AppSemanticColors({
    required this.confirmed,
    required this.pending,
    required this.cancelled,
    required this.warning,
    required this.muted,
  });

  factory AppSemanticColors.fromPalette(AppColorPalette palette) {
    return AppSemanticColors(
      confirmed: palette.confirmed,
      pending: palette.pending,
      cancelled: palette.cancelled,
      warning: palette.warning,
      muted: palette.onSurfaceMuted,
    );
  }

  final Color confirmed;
  final Color pending;
  final Color cancelled;
  final Color warning;

  /// Secondary text color.
  final Color muted;

  /// Legacy aliases used by the components built in class.
  Color get income => confirmed;
  Color get expense => cancelled;
  Color get transfer => pending;

  @override
  AppSemanticColors copyWith({
    Color? confirmed,
    Color? pending,
    Color? cancelled,
    Color? warning,
    Color? muted,
  }) {
    return AppSemanticColors(
      confirmed: confirmed ?? this.confirmed,
      pending: pending ?? this.pending,
      cancelled: cancelled ?? this.cancelled,
      warning: warning ?? this.warning,
      muted: muted ?? this.muted,
    );
  }

  @override
  AppSemanticColors lerp(AppSemanticColors? other, double t) {
    if (other == null) return this;
    return AppSemanticColors(
      confirmed: Color.lerp(confirmed, other.confirmed, t)!,
      pending: Color.lerp(pending, other.pending, t)!,
      cancelled: Color.lerp(cancelled, other.cancelled, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
    );
  }
}

/// Shortcut: `context.semanticColors.confirmed`.
extension SemanticColorsContext on BuildContext {
  AppSemanticColors get semanticColors {
    final colors = Theme.of(this).extension<AppSemanticColors>();
    assert(
      colors != null,
      'AppSemanticColors is missing. Use AppTheme.light() or AppTheme.dark().',
    );
    return colors!;
  }
}
