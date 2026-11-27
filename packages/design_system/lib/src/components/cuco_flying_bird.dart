import 'package:flutter/material.dart';

import '../tokens/app_colors.dart';

/// Animated CUCO mascot for the login scene.
///
/// The bird floats, tilts and flaps its wings while three speed lines fade in
/// sequence. [onDark] renders the light variant on navy backgrounds. Setting
/// [isFlying] to false stops the loop for reduced-motion/preview states.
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
  late final Animation<double> _float;
  late final Animation<double> _wing;
  late final Animation<double> _tilt;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1700),
    );
    _float = Tween<double>(begin: 7, end: -7).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOutSine),
    );
    _wing = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOutSine),
    );
    _tilt = Tween<double>(begin: -0.05, end: 0.05).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOutSine),
    );
    if (widget.isFlying) _controller.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(covariant CucoFlyingBird oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isFlying == oldWidget.isFlying) return;
    if (widget.isFlying) {
      _controller.repeat(reverse: true);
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
          return SizedBox(
            width: widget.size,
            height: widget.size,
            child: Stack(
              alignment: Alignment.center,
              children: [
                _SpeedLines(
                  progress: _wing.value,
                  width: widget.size * 0.62,
                  onDark: widget.onDark,
                ),
                Transform.translate(
                  offset: Offset(0, _float.value),
                  child: Transform.rotate(
                    angle: _tilt.value,
                    child: SizedBox.square(
                      dimension: widget.size,
                      child: CustomPaint(
                        painter: CucoBirdPainter(
                          wingPhase: _wing.value,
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
    required this.progress,
    required this.width,
    required this.onDark,
  });

  final double progress;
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
        _line(0.33, AppColors.light.accent),
        SizedBox(height: width * 0.1),
        _line(0.66, primary),
      ],
    );
  }

  Widget _line(double offset, Color color) {
    final phase = ((progress + offset) % 1).clamp(0.0, 1.0);
    final opacity = 0.25 + 0.65 * (1 - (phase - 0.5).abs() * 2);
    return Opacity(
      opacity: opacity.clamp(0.0, 1.0).toDouble(),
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
    final lift = 18 * wingPhase;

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
