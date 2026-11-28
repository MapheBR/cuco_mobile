import 'package:cuco_design_system/cuco_design_system.dart' hide ShiftStatus;
import 'package:cuco_mobile/data/models/shift.dart';
import 'package:cuco_mobile/scenes/home/home_view.dart';
import 'package:cuco_mobile/scenes/home/home_view_model.dart';
import 'package:cuco_mobile/scenes/shifts/shifts_coordinator.dart';
import 'package:cuco_mobile/scenes/shifts/shifts_view.dart';
import 'package:cuco_mobile/scenes/shifts/shifts_view_model.dart';
import 'package:cuco_mobile/scenes/swaps/swaps_coordinator.dart';
import 'package:cuco_mobile/scenes/swaps/swaps_view.dart';
import 'package:cuco_mobile/scenes/swaps/swaps_view_model.dart';
import 'package:cuco_mobile/scenes/profile/profile_view.dart';
import 'package:cuco_mobile/scenes/profile/profile_view_model.dart';
import 'package:cuco_mobile/shared/app_navigation_bar.dart';
import 'package:cuco_mobile/shared/app_navigator.dart';
import 'package:cuco_mobile/shared/main_tab_coordinator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes.dart';

class _ShiftsCoordinator implements ShiftsCoordinator {
  @override
  void openShiftDetail(Shift shift) {}
}

class _SwapsCoordinator implements SwapsCoordinator {
  @override
  void goBack() {}
}

/// Shell com as rotas reais das abas e o mesmo navigator key do app.
Widget _shell(Widget child) => MaterialApp(
      theme: AppTheme.light(),
      navigatorKey: AppNavigator.key,
      routes: <String, WidgetBuilder>{
        for (final route in MainTabs.routes)
          route: (_) => SizedBox(key: Key('route_$route')),
      },
      home: child,
    );

void _expectFixedBottomNav(WidgetTester tester) {
  final scaffold = tester.widget<Scaffold>(
    find.ancestor(
      of: find.byType(AppNavigationBar),
      matching: find.byType(Scaffold),
    ),
  );
  expect(
    scaffold.bottomNavigationBar,
    isA<AppNavigationBar>(),
    reason: 'a nav bar precisa estar no bottomNavigationBar, não no corpo rolável',
  );
}

void main() {
  testWidgets('MainTabCoordinator troca entre as quatro rotas sem empilhar', (
    tester,
  ) async {
    await tester.pumpWidget(_shell(const SizedBox(key: Key('start'))));

    for (var index = 0; index < MainTabs.routes.length; index++) {
      const MainTabCoordinator().open(index);
      await tester.pumpAndSettle();
      expect(find.byKey(Key('route_${MainTabs.routes[index]}')), findsOneWidget);
    }
  });

  testWidgets('a nav da Home fica fixa e os quatro destinos navegam', (
    tester,
  ) async {
    final vm = HomeViewModel(
      shiftService: FakeShiftService(),
      authService: FakeAuthService(),
      user: fakeUser,
      coordinator: FakeHomeCoordinator(),
    );
    await tester.pumpWidget(_shell(HomeView(viewModel: vm)));
    await tester.pumpAndSettle();

    _expectFixedBottomNav(tester);
    expect(find.byKey(const Key('home_navigation')), findsOneWidget);

    await tester.tap(find.byIcon(Icons.list_alt_outlined));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('route_/shifts')), findsOneWidget);
  });

  testWidgets('Escalas também mantém a nav bar fixa', (tester) async {
    await tester.pumpWidget(
      _shell(
        ShiftsView(
          viewModel: ShiftsViewModel(coordinator: _ShiftsCoordinator()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    _expectFixedBottomNav(tester);
    expect(find.byKey(const Key('shifts_navigation')), findsOneWidget);

    await tester.tap(find.byIcon(Icons.swap_horiz_outlined));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('route_/swaps')), findsOneWidget);
  });

  testWidgets('Trocas também mantém a nav bar fixa', (tester) async {
    await tester.pumpWidget(
      _shell(
        SwapsView(viewModel: SwapsViewModel(coordinator: _SwapsCoordinator())),
      ),
    );
    await tester.pumpAndSettle();
    _expectFixedBottomNav(tester);
    expect(find.byKey(const Key('swaps_navigation')), findsOneWidget);

    await tester.tap(find.byIcon(Icons.home_outlined));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('route_/home')), findsOneWidget);
  });

  testWidgets('Perfil também mantém a nav bar fixa', (tester) async {
    final vm = ProfileViewModel(
      user: fakeUser,
      authService: FakeAuthService(),
      coordinator: FakeProfileCoordinator(),
    );
    await tester.pumpWidget(_shell(ProfileView(viewModel: vm)));
    await tester.pumpAndSettle();
    _expectFixedBottomNav(tester);
    expect(find.byKey(const Key('profile_navigation')), findsOneWidget);

    await tester.tap(find.byIcon(Icons.home_outlined));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('route_/home')), findsOneWidget);
  });
}
