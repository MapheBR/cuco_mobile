import 'package:flutter/foundation.dart';

import '../../data/models/user.dart';
import '../../data/services/auth_service.dart';
import '../../data/services/preference_service.dart';
import 'profile_coordinator.dart';

/// State and actions of the profile scene.
class ProfileViewModel extends ChangeNotifier {
  ProfileViewModel({
    required this._user,
    required this._authService,
    required this._coordinator,
    required this.preferencesService,
  }) {
    loadPreferences();
  }

  final User _user;
  final AuthService _authService;
  final ProfileCoordinator _coordinator;
  final PreferenceService preferencesService;

  bool _isLoading = false;
  bool _reminder = true;
  bool _swapAlert = true;

  bool get reminder => _reminder;
  bool get swapAlert => _swapAlert;

  Future<void> loadPreferences() async {
    try {
      final value = await preferencesService.get();
      _reminder = value.reminder;
      _swapAlert = value.swapAlert;
    } catch (_) {
      // Preferências locais permanecem quando o servidor está fora.
    }
    notifyListeners();
  }

  Future<void> setReminder(bool value) => _save(reminder: value);

  Future<void> setSwapAlert(bool value) => _save(swapAlert: value);

  Future<void> _save({bool? reminder, bool? swapAlert}) async {
    final previous = PreferencesData(
      reminder: _reminder,
      swapAlert: _swapAlert,
    );
    final next = previous.copyWith(reminder: reminder, swapAlert: swapAlert);
    _reminder = next.reminder;
    _swapAlert = next.swapAlert;
    notifyListeners();
    try {
      await preferencesService.update(next);
    } catch (_) {
      _reminder = previous.reminder;
      _swapAlert = previous.swapAlert;
      notifyListeners();
    }
  }

  User get user => _user;
  bool get isLoading => _isLoading;

  String get initials => _user.name.isEmpty
      ? '?'
      : _user.name
            .split(' ')
            .map((part) => part[0])
            .take(2)
            .join()
            .toUpperCase();

  Future<void> signOut() async {
    if (_isLoading) return;
    _isLoading = true;
    notifyListeners();
    try {
      await _authService.logout();
    } catch (_) {
      // Local sign-out must work even if the mock server is offline.
    } finally {
      _isLoading = false;
      notifyListeners();
      _coordinator.goToLogin();
    }
  }

  void back() => _coordinator.goBack();
}
