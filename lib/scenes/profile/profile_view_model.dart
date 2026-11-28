import 'package:flutter/foundation.dart';

import '../../shared/main_tab_coordinator.dart';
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
  bool _reminder = true;
  bool _swapAlert = true;

  bool get reminder => _reminder;
  bool get swapAlert => _swapAlert;

  void setReminder(bool value) {
    _reminder = value;
    notifyListeners();
  }

  void setSwapAlert(bool value) {
    _swapAlert = value;
    notifyListeners();
  }

  User get user => _user;
  bool get isLoading => _isLoading;

  void openTab(int index) => const MainTabCoordinator().open(index);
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
