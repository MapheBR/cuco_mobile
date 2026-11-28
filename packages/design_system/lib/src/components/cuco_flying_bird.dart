import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../tokens/app_colors.dart';

/// LEGACY (v3) mascot animation. Kept only for old tests/gallery; v4 uses
/// [CucoLockupFloat] on the splash and never shows the bird elsewhere.
///
/// The loop uses a continuous sine phase instead of `repeat(reverse: true)`:
/// flapping, floating, tilt and speed lines stay smooth at the loop boundary.
/// [onDark] renders the light variant on navy backgrounds. Setting [isFlying]
/// to false stops the controller for reduced-motion/preview states.
class CucoFlyingBird extends StatefulWidget {
  const CucoFlyingBird({
    super.key,
    this.size = 140,
    this.isFlying = true,
    this.onDark = false,
  });

  /// Side of the square animation area.
  final double size;
  final bool isFlying;
  final bool onDark;

  @override
  State<CucoFlyingBird> createState() => _CucoFlyingBirdState();
}

class _CucoFlyingBirdState extends State<CucoFlyingBird>
    with TickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _phase;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    );
    _phase = Tween<double>(
      begin: 0,
      end: math.pi * 2,
    ).animate(_controller);
    if (widget.isFlying) _controller.repeat();
  }

  @override
  void didUpdateWidget(covariant CucoFlyingBird oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isFlying == oldWidget.isFlying) return;
    if (widget.isFlying) {
      _controller.repeat();
    } else {
      _controller.stop();
      _controller.value = 0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      image: true,
      label: 'CUCO voando',
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final t = _phase.value;
          final float = math.sin(t) * 6;
          final wing = (math.sin(t * 3) + 1) / 2;
          final tilt = math.sin(t) * 0.045;

          return SizedBox(
            width: widget.size,
            height: widget.size,
            child: Stack(
              alignment: Alignment.center,
              children: [
                _SpeedLines(
                  phase: t,
                  width: widget.size * 0.62,
                  onDark: widget.onDark,
                ),
                Transform.translate(
                  offset: Offset(0, float),
                  child: Transform.rotate(
                    angle: tilt,
                    child: SizedBox.square(
                      dimension: widget.size,
                      child: CustomPaint(
                        painter: CucoBirdPainter(
                          wingPhase: wing,
                          onDark: widget.onDark,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _SpeedLines extends StatelessWidget {
  const _SpeedLines({
    required this.phase,
    required this.width,
    required this.onDark,
  });

  final double phase;
  final double width;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final primary = onDark ? Colors.white : AppColors.light.primary;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _line(0, primary),
        SizedBox(height: width * 0.1),
        _line(math.pi * 2 / 3, AppColors.light.accent),
        SizedBox(height: width * 0.1),
        _line(4 * math.pi / 3, primary),
      ],
    );
  }

  Widget _line(double offset, Color color) {
    final wave = (math.sin(phase * 3 + offset) + 1) / 2;
    return Opacity(
      opacity: (0.2 + 0.7 * wave).clamp(0.0, 1.0).toDouble(),
      child: Container(
        width: width,
        height: 6,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(6),
        ),
      ),
    );
  }
}

/// Paints the bird with two flapping wings over a 120x120 logical box.
class CucoBirdPainter extends CustomPainter {
  const CucoBirdPainter({required this.wingPhase, this.onDark = false});

  /// 0 = wings down, 1 = wings up.
  final double wingPhase;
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
    final lift = 16 * wingPhase;

    // Upper wing.
    final upperWing = Path()
      ..moveTo(62, 46)
      ..quadraticBezierTo(36, 40 - lift, 18, 58 - lift)
      ..quadraticBezierTo(42, 62 - lift * 0.4, 66, 66)
      ..close();
    canvas.drawPath(upperWing, navy);

    // Lower wing.
    final lowerWing = Path()
      ..moveTo(70, 82)
      ..quadraticBezierTo(48, 92 + lift * 0.4, 32, 104 - lift)
      ..quadraticBezierTo(56, 100, 78, 94)
      ..close();
    canvas.drawPath(lowerWing, orange);

    // Body, head and beak.
    canvas.drawCircle(const Offset(74, 70), 28, navy);
    canvas.drawCircle(const Offset(78, 42), 20, white);
    final beak = Path()
      ..moveTo(92, 34)
      ..lineTo(115, 40)
      ..lineTo(92, 50)
      ..close();
    canvas.drawPath(beak, orange);
    canvas.drawCircle(const Offset(81, 37), 5.5, navy);
    canvas.drawCircle(const Offset(83, 35.5), 2, white);

    // Clock.
    canvas.drawCircle(const Offset(66, 74), 18, white);
    canvas.drawCircle(
      const Offset(66, 74),
      18,
      Paint()
        ..color = primaryColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
    final hand = Paint()
      ..color = primaryColor
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 3;
    canvas.drawLine(const Offset(66, 74), const Offset(66, 63), hand);
    canvas.drawLine(const Offset(66, 74), const Offset(74, 79), hand);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CucoBirdPainter oldDelegate) =>
      oldDelegate.wingPhase != wingPhase || oldDelegate.onDark != onDark;
}
