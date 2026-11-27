import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../tokens/app_colors.dart';
import '../tokens/app_spacing.dart';
import '../tokens/app_typography.dart';

/// CUCO wordmark: the mascot drawn as vector art plus the product name.
///
/// No image asset or external package is needed — the mark is painted with
/// the palette tokens. Set [onDark] to use the light variant on navy surfaces.
class CucoLogo extends StatelessWidget {
  const CucoLogo({
    super.key,
    this.size = 120,
    this.showWordmark = true,
    this.onDark = false,
  });

  /// Side of the square mascot mark.
  final double size;

  /// Whether to render the "CUCO" text below the mark.
  final bool showWordmark;

  /// Light variant for dark/navy backgrounds.
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final mark = Semantics(
      image: true,
      label: 'Logo CUCO',
      child: SizedBox.square(
        dimension: size,
        child: CustomPaint(painter: CucoMarkPainter(onDark: onDark)),
      ),
    );

    if (!showWordmark) return mark;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        mark,
        SizedBox(height: size * 0.02 + AppSpacing.xs),
        Text(
          'CUCO',
          style: AppTypography.displayLarge.copyWith(
            fontSize: size * 0.34,
            color: onDark ? Colors.white : AppColors.light.primary,
            letterSpacing: size * 0.02,
          ),
        ),
      ],
    );
  }
}

/// Paints the mascot in a 120x120 logical box.
class CucoMarkPainter extends CustomPainter {
  const CucoMarkPainter({this.onDark = false});

  final bool onDark;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 120;
    canvas.save();
    canvas.scale(scale, scale);

    final primaryColor = onDark ? Colors.white : AppColors.light.primary;
    final faceColor = onDark ? AppColors.light.primary : Colors.white;
    final navy = Paint()..color = primaryColor;
    final orange = Paint()..color = AppColors.light.accent;
    final white = Paint()..color = faceColor;
    final outline = Paint()
      ..color = primaryColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;
    final hand = Paint()
      ..color = primaryColor
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 4;

    // Speed lines behind the bird.
    _roundedBar(canvas, const Rect.fromLTWH(6, 46, 34, 10), navy);
    _roundedBar(canvas, const Rect.fromLTWH(0, 62, 34, 10), orange);
    _roundedBar(canvas, const Rect.fromLTWH(6, 78, 34, 10), navy);

    // Tail and body.
    final tail = Path()
      ..moveTo(62, 104)
      ..lineTo(34, 96)
      ..lineTo(58, 78)
      ..close();
    canvas.drawPath(tail, navy);
    canvas.drawCircle(const Offset(72, 72), 34, navy);

    // Head.
    canvas.drawCircle(const Offset(78, 36), 24, white);

    // Feathers.
    final feather = Path()
      ..moveTo(58, 26)
      ..quadraticBezierTo(48, 8, 64, 14)
      ..quadraticBezierTo(70, 4, 82, 16)
      ..quadraticBezierTo(94, 8, 98, 24)
      ..lineTo(88, 30)
      ..close();
    canvas.drawPath(feather, navy);

    // Beak: orange upper triangle with a navy cut suggesting an open bill.
    final beak = Path()
      ..moveTo(94, 28)
      ..lineTo(119, 34)
      ..lineTo(94, 46)
      ..close();
    canvas.drawPath(beak, orange);
    final split = Path()
      ..moveTo(95, 36)
      ..lineTo(112, 35)
      ..lineTo(96, 42)
      ..close();
    canvas.drawPath(split, navy);

    // Eye.
    canvas.drawCircle(const Offset(82, 30), 6.5, navy);
    canvas.drawCircle(const Offset(84, 28.5), 2.4, white);

    // Clock on the chest.
    canvas.drawCircle(const Offset(62, 76), 23, white);
    canvas.drawCircle(const Offset(62, 76), 23, outline);
    canvas.drawLine(const Offset(62, 76), const Offset(62, 63), hand);
    canvas.drawLine(const Offset(62, 76), const Offset(72, 83), hand);
    for (final angle in [0.0, math.pi / 2, math.pi, 3 * math.pi / 2]) {
      canvas.drawCircle(
        Offset(62 + 15 * math.cos(angle), 76 + 15 * math.sin(angle)),
        1.6,
        navy,
      );
    }

    canvas.restore();
  }

  void _roundedBar(Canvas canvas, Rect rect, Paint paint) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(6)),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CucoMarkPainter oldDelegate) =>
      oldDelegate.onDark != onDark;
}
