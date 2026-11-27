import 'package:cuco_design_system/cuco_design_system.dart';
import 'package:cuco_mobile/scenes/profile/profile_view.dart';
import 'package:cuco_mobile/scenes/profile/profile_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes.dart';

Widget _app(ProfileViewModel vm) => MaterialApp(
      theme: AppTheme.light(),
      home: ProfileView(viewModel: vm),
    );

void main() {
  testWidgets('renders the collaborator data', (tester) async {
    final vm = ProfileViewModel(
      user: fakeUser,
      authService: FakeAuthService(),
      coordinator: FakeProfileCoordinator(),
    );
    await tester.pumpWidget(_app(vm));
    await tester.pumpAndSettle();

    expect(find.text('Ana Ribeiro'), findsOneWidget);
    expect(find.textContaining('ana@cuco.com.br'), findsOneWidget);
    expect(find.textContaining('Colaboradora'), findsOneWidget);
    expect(find.byType(AppAvatar), findsOneWidget);
  });

  testWidgets('sign out delegates to the coordinator', (tester) async {
    final coordinator = FakeProfileCoordinator();
    final vm = ProfileViewModel(
      user: fakeUser,
      authService: FakeAuthService(),
      coordinator: coordinator,
    );
    await tester.pumpWidget(_app(vm));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('profile_sign_out')));
    await tester.pumpAndSettle();

    expect(find.text('Sair da conta?'), findsOneWidget);
    await tester.tap(find.text('Sair'));
    await tester.pumpAndSettle();

    expect(coordinator.loginCalls, 1);
  });

  testWidgets('back button delegates to the coordinator', (tester) async {
    final coordinator = FakeProfileCoordinator();
    final vm = ProfileViewModel(
      user: fakeUser,
      authService: FakeAuthService(),
      coordinator: coordinator,
    );
    await tester.pumpWidget(_app(vm));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('profile_back')));
    await tester.pumpAndSettle();

    expect(coordinator.backCalls, 1);
  });
}
