import 'package:cuco_mobile/scenes/profile/profile_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes.dart';
import '../fakes_prototype.dart';

void main() {
  group('ProfileViewModel', () {
    test('initials uses the first and last names', () {
      final vm = ProfileViewModel(
        user: fakeUser,
        authService: FakeAuthService(),
        coordinator: FakeProfileCoordinator(),
        preferencesService: const FakePreferenceService(),
      );

      expect(vm.initials, 'AR');
    });

    test('signOut calls logout and navigates to login', () async {
      final auth = FakeAuthService();
      final coordinator = FakeProfileCoordinator();
      final vm = ProfileViewModel(
        user: fakeUser,
        authService: auth,
        coordinator: coordinator,
        preferencesService: const FakePreferenceService(),
      );

      await vm.signOut();

      expect(auth.logoutCalls, 1);
      expect(coordinator.loginCalls, 1);
      expect(vm.isLoading, isFalse);
    });

    test('signOut still navigates when the server fails', () async {
      final coordinator = FakeProfileCoordinator();
      final vm = ProfileViewModel(
        user: fakeUser,
        authService: FakeAuthService(error: ApiError('offline')),
        coordinator: coordinator,
        preferencesService: const FakePreferenceService(),
      );

      await vm.signOut();

      expect(coordinator.loginCalls, 1);
    });

    test('back delegates to the coordinator', () {
      final coordinator = FakeProfileCoordinator();
      final vm = ProfileViewModel(
        user: fakeUser,
        authService: FakeAuthService(),
        coordinator: coordinator,
        preferencesService: const FakePreferenceService(),
      );

      vm.back();

      expect(coordinator.backCalls, 1);
    });
  });
}
