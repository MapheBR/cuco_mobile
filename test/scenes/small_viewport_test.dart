import 'package:cuco_design_system/cuco_design_system.dart' hide ShiftStatus;
import 'package:cuco_mobile/data/models/shift.dart';
import 'package:cuco_mobile/scenes/home/home_view.dart';
import 'package:cuco_mobile/scenes/home/home_view_model.dart';
import 'package:cuco_mobile/scenes/login/login_view.dart';
import 'package:cuco_mobile/scenes/login/login_view_model.dart';
import 'package:cuco_mobile/scenes/profile/profile_view.dart';
import 'package:cuco_mobile/scenes/profile/profile_view_model.dart';
import 'package:cuco_mobile/scenes/splash/splash_coordinator.dart';
import 'package:cuco_mobile/scenes/splash/splash_view.dart';
import 'package:cuco_mobile/scenes/splash/splash_view_model.dart';
import 'package:cuco_mobile/scenes/shift_detail/shift_detail_view.dart';
import 'package:cuco_mobile/scenes/shift_detail/shift_detail_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes.dart';
import '../fakes_prototype.dart';

Widget _app(Widget home) => MaterialApp(theme: AppTheme.light(), home: home);

Future<void> _pump(WidgetTester tester, [int times = 6]) async {
  for (var i = 0; i < times; i++) {
    await tester.pump(const Duration(milliseconds: 32));
  }
}

class _FakeSplashCoordinator implements SplashCoordinator {
  @override
  void goToLogin() {}

  @override
  void goToHome() {}
}

void _smallViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(320, 480);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  testWidgets('splash does not overflow on a small viewport', (tester) async {
    _smallViewport(tester);
    final vm = SplashViewModel(
      coordinator: _FakeSplashCoordinator(),
      duration: const Duration(seconds: 5),
    );
    await tester.pumpWidget(_app(SplashView(viewModel: vm)));
    await _pump(tester);

    expect(tester.takeException(), isNull);
  });

  testWidgets('login does not overflow on a small viewport', (tester) async {
    _smallViewport(tester);
    final vm = LoginViewModel(
      serverLogin: FakeLoginServer(),
      coordinator: FakeLoginCoordinator(),
    );
    await tester.pumpWidget(_app(LoginView(viewModel: vm)));
    await _pump(tester);

    expect(tester.takeException(), isNull);
    expect(find.byKey(const Key('login_submit')), findsOneWidget);
  });

  testWidgets('home does not overflow on a small viewport', (tester) async {
    _smallViewport(tester);
    final vm = HomeViewModel(
      shiftService: FakeShiftService(),
      authService: FakeAuthService(),
      user: fakeUser,
      coordinator: FakeHomeCoordinator(),
      notifications: const FakeNotificationService(),
      attendance: const FakeAttendanceService(),
    );
    await tester.pumpWidget(_app(HomeView(viewModel: vm)));
    await _pump(tester);

    expect(tester.takeException(), isNull);
  });

  testWidgets('detail does not overflow on a small viewport', (tester) async {
    _smallViewport(tester);
    final vm = ShiftDetailViewModel(
      shift: fakeShift(status: ShiftStatus.pending),
      shiftService: FakeShiftService(),
      coordinator: FakeShiftDetailCoordinator(),
    );
    await tester.pumpWidget(_app(ShiftDetailView(viewModel: vm)));
    await _pump(tester);

    expect(tester.takeException(), isNull);
  });

  testWidgets('profile does not overflow on a small viewport', (tester) async {
    _smallViewport(tester);
    final vm = ProfileViewModel(
      user: fakeUser,
      authService: FakeAuthService(),
      coordinator: FakeProfileCoordinator(),
      preferencesService: const FakePreferenceService(),
    );
    await tester.pumpWidget(_app(ProfileView(viewModel: vm)));
    await _pump(tester);

    expect(tester.takeException(), isNull);
  });
}
