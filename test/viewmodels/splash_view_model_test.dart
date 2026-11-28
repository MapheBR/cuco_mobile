import 'package:cuco_mobile/scenes/splash/splash_coordinator.dart';
import 'package:cuco_mobile/scenes/splash/splash_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeSplashCoordinator implements SplashCoordinator {
  int calls = 0;

  @override
  void goToLogin() => calls++;

  @override
  void goToHome() => calls++;
}

void main() {
  group('SplashViewModel', () {
    test('navigates to login after the duration', () async {
      final coordinator = _FakeSplashCoordinator();
      final vm = SplashViewModel(
        coordinator: coordinator,
        duration: const Duration(milliseconds: 20),
      );

      vm.start();
      expect(vm.isFinished, isFalse);

      await Future<void>.delayed(const Duration(milliseconds: 60));

      expect(vm.isFinished, isTrue);
      expect(coordinator.calls, 1);
      vm.dispose();
    });

    test('dispose cancels the pending navigation', () async {
      final coordinator = _FakeSplashCoordinator();
      final vm = SplashViewModel(
        coordinator: coordinator,
        duration: const Duration(milliseconds: 80),
      );

      vm.start();
      vm.dispose();
      await Future<void>.delayed(const Duration(milliseconds: 120));

      expect(coordinator.calls, 0);
    });

    test('start is idempotent', () async {
      final coordinator = _FakeSplashCoordinator();
      final vm = SplashViewModel(
        coordinator: coordinator,
        duration: const Duration(milliseconds: 20),
      );

      vm.start();
      vm.start();
      await Future<void>.delayed(const Duration(milliseconds: 60));

      expect(coordinator.calls, 1);
      vm.dispose();
    });
  });
}
