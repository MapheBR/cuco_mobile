import 'package:flutter/widgets.dart';

import '../../core/config/app_config.dart';
import '../../core/network/api_client.dart';
import '../../data/models/user.dart';
import '../../data/services/auth_service.dart';
import '../../data/services/preference_service.dart';
import '../../shared/app_session.dart';
import 'profile_coordinator.dart';
import 'profile_view.dart';
import 'profile_view_model.dart';

/// Assembles the profile scene with its dependencies injected.
abstract final class ProfileFactory {
  /// Fallback user for deep links.
  static const User currentUser = User(
    id: 'user-1',
    name: 'Ana Ribeiro',
    email: 'ana@cuco.com.br',
    role: 'collaborator',
  );

  static Widget make({required User user}) {
    final session = appSession.value;
    final client = ApiClient(baseUrl: AppConfig.baseUrl, token: session?.token);
    final viewModel = ProfileViewModel(
      user: user,
      authService: HttpAuthService(client),
      coordinator: const DefaultProfileCoordinator(),
      preferencesService: PreferenceService(client),
    );
    return ProfileView(viewModel: viewModel);
  }
}
