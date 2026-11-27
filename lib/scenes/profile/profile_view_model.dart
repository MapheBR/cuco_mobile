import 'package:flutter/foundation.dart';

import '../../data/models/user.dart';
import '../../data/services/auth_service.dart';
import 'profile_coordinator.dart';

/// State and actions of the profile scene.
class ProfileViewModel extends ChangeNotifier {
  ProfileViewModel({
    required this._user,
    required this._authService,
    required this._coordinator,
  });

  final User _user;
  final AuthService _authService;
  final ProfileCoordinator _coordinator;

  bool _isLoading = false;

  User get user => _user;
  bool get isLoading => _isLoading;
  String get initials => _user.name.isEmpty
      ? '?'
      : _user.name.split(' ').map((part) => part[0]).take(2).join().toUpperCase();

  Future<void> signOut() async {
    if (_isLoading) return;
    _isLoading = true;
    notifyListeners();
    try {
      await _authService.logout();
    } catch (_) {
      // Local sign-out must work even when the mock server is offline.
    } finally {
      _isLoading = false;
      notifyListeners();
      _coordinator.goToLogin();
    }
  }

  void back() => _coordinator.goBack();
}
