import 'package:flutter/material.dart';

/// Raw color palette of the CUCO design system.
///
/// Two palettes, one per brightness, with the same field names so the theme
/// can be built from either one. Widgets never read these directly; they go
/// through [ThemeData] or `AppSemanticColors`.
class AppColorPalette {
  const AppColorPalette({
    required this.primary,
    required this.onPrimary,
    required this.primaryContainer,
    required this.onPrimaryContainer,
    required this.accent,
    required this.onAccent,
    required this.accentContainer,
    required this.onAccentContainer,
    required this.background,
    required this.surface,
    required this.surfaceVariant,
    required this.onSurface,
    required this.onSurfaceMuted,
    required this.outline,
    required this.confirmed,
    required this.pending,
    required this.cancelled,
    required this.warning,
    required this.error,
    required this.onError,
  });

  final Color primary;
  final Color onPrimary;
  final Color primaryContainer;
  final Color onPrimaryContainer;

  /// Orange from the CUCO logo: beak, speed lines and attention states.
  final Color accent;
  final Color onAccent;
  final Color accentContainer;
  final Color onAccentContainer;

  final Color background;
  final Color surface;
  final Color surfaceVariant;
  final Color onSurface;
  final Color onSurfaceMuted;
  final Color outline;

  /// Domain colors of a shift.
  final Color confirmed;
  final Color pending;
  final Color cancelled;
  final Color warning;
  final Color error;
  final Color onError;

  /// Legacy aliases kept for the components built in class.
  Color get income => confirmed;
  Color get expense => cancelled;
  Color get transfer => pending;
}

/// The two official CUCO palettes.
abstract final class AppColors {
  /// Light palette: deep navy + orange on soft neutral grounds.
  static const AppColorPalette light = AppColorPalette(
    primary: Color(0xFF0B1B3D),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFE7EAF3),
    onPrimaryContainer: Color(0xFF0B1B3D),
    accent: Color(0xFFF58220),
    onAccent: Color(0xFFFFFFFF),
    accentContainer: Color(0xFFFFF0E4),
    onAccentContainer: Color(0xFF7A3A05),
    background: Color(0xFFF5F7FA),
    surface: Color(0xFFFFFFFF),
    surfaceVariant: Color(0xFFEEF1F6),
    onSurface: Color(0xFF141B2E),
    onSurfaceMuted: Color(0xFF667085),
    outline: Color(0xFFDCE1E8),
    confirmed: Color(0xFF2E9E6B),
    pending: Color(0xFFF58220),
    cancelled: Color(0xFFD64545),
    warning: Color(0xFFF58220),
    error: Color(0xFFD64545),
    onError: Color(0xFFFFFFFF),
  );

  /// Dark palette: the same hues lifted so they read on dark grounds.
  static const AppColorPalette dark = AppColorPalette(
    primary: Color(0xFF7E9BE0),
    onPrimary: Color(0xFF0B1B3D),
    primaryContainer: Color(0xFF16264D),
    onPrimaryContainer: Color(0xFFDCE6FF),
    accent: Color(0xFFFFA451),
    onAccent: Color(0xFF2A1200),
    accentContainer: Color(0xFF4A2A0D),
    onAccentContainer: Color(0xFFFFD8B0),
    background: Color(0xFF0F1421),
    surface: Color(0xFF171E2E),
    surfaceVariant: Color(0xFF222B3E),
    onSurface: Color(0xFFEFF2F8),
    onSurfaceMuted: Color(0xFF9BA6BC),
    outline: Color(0xFF37425A),
    confirmed: Color(0xFF5FBF93),
    pending: Color(0xFFFFA451),
    cancelled: Color(0xFFE07A6C),
    warning: Color(0xFFFFA451),
    error: Color(0xFFE07A6C),
    onError: Color(0xFF2A0F0B),
  );
}
