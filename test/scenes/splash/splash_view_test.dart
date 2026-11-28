import 'package:cuco_design_system/cuco_design_system.dart';
import 'package:cuco_mobile/scenes/splash/splash_coordinator.dart';
import 'package:cuco_mobile/scenes/splash/splash_view.dart';
import 'package:cuco_mobile/scenes/splash/splash_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeSplashCoordinator implements SplashCoordinator {
  int calls = 0;

  @override
  void goToLogin() => calls++;

  @override
  void goToHome() => calls++;
}

Widget _app(SplashViewModel vm) => MaterialApp(
  theme: AppTheme.light(),
  home: SplashView(viewModel: vm),
);

void main() {
  testWidgets('shows the complete lockup and the CUCO wordmark', (
    tester,
  ) async {
    final vm = SplashViewModel(
      coordinator: _FakeSplashCoordinator(),
      duration: const Duration(milliseconds: 500),
    );
    await tester.pumpWidget(_app(vm));
    await tester.pump(const Duration(milliseconds: 32));

    expect(find.byKey(const Key('splash_lockup')), findsOneWidget);
    expect(find.byType(CucoLogoImage), findsOneWidget);
    expect(find.text('Gestão de escalas'), findsOneWidget);
    expect(find.text('Preparando sua próxima escala'), findsOneWidget);
    expect(find.byType(CucoLockupFloat), findsOneWidget);
  });

  testWidgets('delegates to the coordinator when the timer completes', (
    tester,
  ) async {
    final coordinator = _FakeSplashCoordinator();
    final vm = SplashViewModel(
      coordinator: coordinator,
      duration: const Duration(milliseconds: 40),
    );
    await tester.pumpWidget(_app(vm));
    await tester.pump(const Duration(milliseconds: 80));

    expect(coordinator.calls, 1);
  });
}
