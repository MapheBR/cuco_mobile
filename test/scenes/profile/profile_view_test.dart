import 'package:cuco_design_system/cuco_design_system.dart';
import 'package:cuco_mobile/scenes/profile/profile_view.dart';
import 'package:cuco_mobile/scenes/profile/profile_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes.dart';
import '../../fakes_prototype.dart';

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
      preferencesService: const FakePreferenceService(),
    );
    await tester.pumpWidget(_app(vm));
    await tester.pumpAndSettle();

    expect(find.text('Ana Ribeiro'), findsOneWidget);
    expect(find.text('ana@cuco.com.br'), findsOneWidget);
    expect(find.text('Colaborador'), findsOneWidget);
    expect(find.textContaining('Colaboradora'), findsNothing);
    expect(find.byType(AppAvatar), findsOneWidget);
    expect(find.byType(AppButton), findsOneWidget);
    final signOut = tester.widget<AppButton>(
      find.byKey(const Key('profile_sign_out')),
    );
    expect(signOut.label, 'Sair da conta');
    expect(signOut.icon, Icons.logout);
    expect(signOut.variant, AppButtonVariant.secondary);
  });

  testWidgets('renders Gabriel with the same collaborator structure', (
    tester,
  ) async {
    final vm = ProfileViewModel(
      user: fakeUser.copyWith(
        id: 'user-2',
        name: 'Gabriel Silveira',
        email: 'gabriel@cuco.com.br',
      ),
      authService: FakeAuthService(),
      coordinator: FakeProfileCoordinator(),
      preferencesService: const FakePreferenceService(),
    );
    await tester.pumpWidget(_app(vm));
    await tester.pumpAndSettle();

    expect(find.text('Gabriel Silveira'), findsOneWidget);
    expect(find.text('gabriel@cuco.com.br'), findsOneWidget);
    expect(find.text('Colaborador'), findsOneWidget);
    expect(find.textContaining('Colaboradora'), findsNothing);
    expect(find.byType(SettingsCard), findsOneWidget);
    final signOut = tester.widget<AppButton>(
      find.byKey(const Key('profile_sign_out')),
    );
    expect(signOut.label, 'Sair da conta');
    expect(signOut.icon, Icons.logout);
    expect(signOut.variant, AppButtonVariant.secondary);
  });

  testWidgets('sign out delegates to the coordinator', (tester) async {
    final coordinator = FakeProfileCoordinator();
    final vm = ProfileViewModel(
      user: fakeUser,
      authService: FakeAuthService(),
      coordinator: coordinator,
      preferencesService: const FakePreferenceService(),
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
}
