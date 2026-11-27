import 'dart:async';

import 'package:flutter/foundation.dart';

import 'splash_coordinator.dart';

/// State and timing of the splash scene. No widget or context here.
class SplashViewModel extends ChangeNotifier {
  SplashViewModel({
    required this.coordinator,
    this.duration = const Duration(milliseconds: 2200),
  });

  final SplashCoordinator coordinator;

  /// How long the mascot stays before the login scene.
  final Duration duration;

  Timer? _timer;
  bool _isFinished = false;

  bool get isFinished => _isFinished;

  /// Starts the one-shot timer. Safe to call more than once.
  void start() {
    if (_timer != null) return;
    _timer = Timer(duration, () {
      _isFinished = true;
      notifyListeners();
      coordinator.goToLogin();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
