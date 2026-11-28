import 'package:cuco_design_system/cuco_design_system.dart';
import 'package:flutter/material.dart';

import 'splash_view_model.dart';

/// Splash screen: renders the mascot animation and forwards completion to
/// the ViewModel. All timing and navigation live outside the View.
class SplashView extends StatefulWidget {
  const SplashView({required this.viewModel, super.key});

  final SplashViewModel viewModel;

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView> {
  @override
  void initState() {
    super.initState();
    widget.viewModel.start();
  }

  @override
  void dispose() {
    widget.viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.viewModel,
      builder: (context, _) {
        return TweenAnimationBuilder<double>(
          key: const Key('splash_progress'),
          tween: Tween<double>(begin: 0, end: 1),
          duration: widget.viewModel.duration,
          curve: Curves.easeOutCubic,
          builder: (context, value, _) {
            final reduceMotion = MediaQuery.disableAnimationsOf(context);
            return Semantics(
              label: 'Carregando CUCO',
              child: CucoSplash(
                progress: value,
                isFloating: !reduceMotion,
              ),
            );
          },
        );
      },
    );
  }
}
