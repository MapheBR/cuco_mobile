import 'package:cuco_design_system/cuco_design_system.dart';
import 'package:cuco_mobile/data/models/shift.dart';
import 'package:cuco_mobile/data/models/user.dart';
import 'package:cuco_mobile/scenes/home/home_coordinator.dart';
import 'package:cuco_mobile/scenes/home/home_view.dart';
import 'package:cuco_mobile/scenes/home/home_view_model.dart';
import 'package:cuco_mobile/shared/app_navigation_bar.dart';
import 'package:cuco_mobile/shared/app_session.dart';
import 'package:cuco_mobile/shared/main_shell.dart';
import 'package:cuco_mobile/shared/main_tab_coordinator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes.dart';
import '../fakes_prototype.dart';

class _Coord implements HomeCoordinator {
  @override
  void openShiftDetail(Shift shift) {}
  @override
  void openProfile(User user) {}
  @override
  void goToProfile(User user) {}
  @override
  void goToLogin() {}
  @override
  void openCalendar() {}
  @override
  void openShifts() {}
  @override
  void openSwaps() {}
  @override
  void openNotifications() {}
  @override
  void openAttendance() {}
}

void main() {
  tearDown(() {
    appSession.value = null;
    activeTab.value = MainTabs.home;
  });

  testWidgets('atalho Trocas seleciona aba sem criar outro MainShell', (
    tester,
  ) async {
    appSession.value = const AppSession(
      user: fakeUser,
      token: 'mock-jwt-user-1',
    );
    activeTab.value = MainTabs.home;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: MainShell(
          session: appSession.value!,
          tabs: [
            HomeView(
              viewModel: HomeViewModel(
                shiftService: FakeShiftService(),
                authService: FakeAuthService(),
                user: fakeUser,
                coordinator: const DefaultHomeCoordinator(),
                notifications: const FakeNotificationService(),
                attendance: const FakeAttendanceService(),
              ),
            ),
            const SizedBox(key: Key('tab_shifts')),
            const SizedBox(key: Key('tab_swaps')),
            const SizedBox(key: Key('tab_profile')),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(MainShell), findsOneWidget);
    await tester.tap(find.text('Trocar'));
    await tester.pumpAndSettle();

    expect(find.byType(MainShell), findsOneWidget);
    expect(activeTab.value, MainTabs.swaps);
    final bar = tester.widget<AppNavigationBar>(find.byType(AppNavigationBar));
    expect(bar.selectedIndex, MainTabs.swaps);
  });
}
