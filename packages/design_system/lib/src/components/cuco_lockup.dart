import 'package:flutter/material.dart';

import '../tokens/app_colors.dart';
import 'cuco_wordmark.dart';

/// Complete CUCO lockup: the minimal bird plus the wordmark.
///
/// Uso exclusivo na tela de carregamento (regra v4). O pássaro é desenhado
/// com a paleta da marca: corpo branco, bico e linhas de asa em `#FF7A00`.
class CucoLockup extends StatelessWidget {
  const CucoLockup({
    super.key,
    this.width = 260,
    this.onDark = true,
  });

  /// Total width of the horizontal lockup.
  final double width;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final markWidth = width * 0.42;
    return Semantics(
      label: 'Logo CUCO',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: markWidth,
            height: markWidth * 0.7,
            child: CustomPaint(painter: CucoMarkV4Painter(onDark: onDark)),
          ),
          SizedBox(width: width * 0.02),
          CucoWordmark(
            fontSize: width * 0.16,
            onDark: onDark,
          ),
        ],
      ),
    );
  }
}

/// Paints the minimal bird in a 120x84 logical box.
class CucoMarkV4Painter extends CustomPainter {
  const CucoMarkV4Painter({this.onDark = true});

  /// True for navy backgrounds; false for light surfaces.
  final bool onDark;

  @override
  void paint(Canvas canvas, Size size) {
    final scaleX = size.width / 120;
    final scaleY = size.height / 84;
    canvas.save();
    canvas.scale(scaleX, scaleY);

    final white = Paint()
      ..color = onDark ? Colors.white : AppColors.light.primary;
    final orange = Paint()..color = AppColors.light.accent;
    final navy = Paint()
      ..color = onDark ? AppColors.light.primary : Colors.white;

    // Wing speed lines.
    _bar(canvas, const Rect.fromLTWH(0, 24, 62, 9), white);
    _bar(canvas, const Rect.fromLTWH(0, 42, 62, 9), orange);

    // Lower wing / tail sweep.
    final tail = Path()
      ..moveTo(52, 44)
      ..quadraticBezierTo(30, 58, 8, 72)
      ..quadraticBezierTo(44, 72, 70, 56)
      ..close();
    canvas.drawPath(tail, white);

    // Body and head.
    canvas.drawCircle(const Offset(76, 38), 24, white);
    final crest = Path()
      ..moveTo(62, 24)
      ..quadraticBezierTo(70, 10, 84, 18)
      ..lineTo(76, 30)
      ..close();
    canvas.drawPath(crest, white);

    // Beak.
    final beak = Path()
      ..moveTo(94, 32)
      ..lineTo(118, 39)
      ..lineTo(94, 45)
      ..close();
    canvas.drawPath(beak, orange);

    // Eye.
    canvas.drawCircle(const Offset(84, 31), 4.2, navy);

    canvas.restore();
  }

  void _bar(Canvas canvas, Rect rect, Paint paint) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(6)),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CucoMarkV4Painter oldDelegate) =>
      oldDelegate.onDark != onDark;
}
