import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'cuco_lockup.dart';

/// Complete CUCO lockup with a gentle floating loop for the splash.
///
/// Only the splash animates the brand. With "reduce motion" the caller sets
/// [isFloating] to false and the lockup stays still.
class CucoLockupFloat extends StatefulWidget {
  const CucoLockupFloat({
    super.key,
    this.width = 260,
    this.isFloating = true,
  });

  final double width;
  final bool isFloating;

  @override
  State<CucoLockupFloat> createState() => _CucoLockupFloatState();
}

class _CucoLockupFloatState extends State<CucoLockupFloat>
    with TickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _phase;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    );
    _phase = Tween<double>(
      begin: 0,
      end: math.pi * 2,
    ).animate(_controller);
    if (widget.isFloating) _controller.repeat();
  }

  @override
  void didUpdateWidget(covariant CucoLockupFloat oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isFloating == oldWidget.isFloating) return;
    if (widget.isFloating) {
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
      label: 'Logo CUCO flutuando',
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final offset = math.sin(_phase.value) * 5;
          return Transform.translate(
            offset: Offset(0, offset),
            child: CucoLockup(width: widget.width),
          );
        },
      ),
    );
  }
}
