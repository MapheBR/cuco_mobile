import 'package:flutter/material.dart';

/// Raw color palette of the CUCO design system — identidade minimalista v4.
///
/// Cores extraídas do novo lockup: azul-marinho `#0B1B3D` e laranja
/// `#FF7A00`. Para texto sobre branco, use o âmbar escuro `#8A4306`.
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
    required this.outlineStrong,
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

  /// Laranja da marca. Formas e destaques; texto sempre navy sobre ele.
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
  final Color outlineStrong;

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
  /// Light palette: navy + vibrant orange on soft neutral grounds.
  static const AppColorPalette light = AppColorPalette(
    primary: Color(0xFF0B1B3D),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFE8EEFB),
    onPrimaryContainer: Color(0xFF0B1B3D),
    accent: Color(0xFFFF7A00),
    onAccent: Color(0xFF0B1B3D),
    accentContainer: Color(0xFFFFF1E6),
    onAccentContainer: Color(0xFF8A4306),
    background: Color(0xFFF4F6FA),
    surface: Color(0xFFFFFFFF),
    surfaceVariant: Color(0xFFEEF1F6),
    onSurface: Color(0xFF141B2E),
    onSurfaceMuted: Color(0xFF5B6475),
    outline: Color(0xFFDCE1E8),
    outlineStrong: Color(0xFFB8C1CF),
    confirmed: Color(0xFF1F7A52),
    pending: Color(0xFFFF7A00),
    cancelled: Color(0xFFB42E2E),
    warning: Color(0xFF8A4306),
    error: Color(0xFFB42E2E),
    onError: Color(0xFFFFFFFF),
  );

  /// Dark palette: same hues lifted for dark grounds.
  static const AppColorPalette dark = AppColorPalette(
    primary: Color(0xFF8FA8E6),
    onPrimary: Color(0xFF0B1B3D),
    primaryContainer: Color(0xFF16264D),
    onPrimaryContainer: Color(0xFFDCE6FF),
    accent: Color(0xFFFF9A3D),
    onAccent: Color(0xFF0B1B3D),
    accentContainer: Color(0xFF4A2A0D),
    onAccentContainer: Color(0xFFFFD8B0),
    background: Color(0xFF0F1421),
    surface: Color(0xFF171E2E),
    surfaceVariant: Color(0xFF222B3E),
    onSurface: Color(0xFFEFF2F8),
    onSurfaceMuted: Color(0xFFA4AEC0),
    outline: Color(0xFF37425A),
    outlineStrong: Color(0xFF5A6780),
    confirmed: Color(0xFF6DD0A2),
    pending: Color(0xFFFFA451),
    cancelled: Color(0xFFE88383),
    warning: Color(0xFFFFB877),
    error: Color(0xFFE88383),
    onError: Color(0xFF2A0F0B),
  );
}
