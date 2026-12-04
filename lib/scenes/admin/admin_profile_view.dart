import 'package:cuco_design_system/cuco_design_system.dart';
import 'package:flutter/material.dart';

import '../../core/config/app_config.dart';
import '../../core/network/api_client.dart';
import '../../data/models/user.dart';
import '../../data/services/preference_service.dart';

/// Perfil do administrador; mesma identidade visual do colaborador, mantendo
/// permissões próprias e o fluxo de sessão administrativa.
class AdminProfileView extends StatefulWidget {
  const AdminProfileView({
    super.key,
    required this.user,
    required this.onSignOut,
    this.token,
  });

  final User user;
  final VoidCallback onSignOut;
  final String? token;

  @override
  State<AdminProfileView> createState() => _AdminProfileViewState();
}

class _AdminProfileViewState extends State<AdminProfileView> {
  late final PreferenceService _preferences;
  bool _reminder = false;
  bool _swapAlert = false;

  @override
  void initState() {
    super.initState();
    _preferences = PreferenceService(
      ApiClient(baseUrl: AppConfig.baseUrl, token: widget.token),
    );
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    try {
      final data = await _preferences.get();
      if (!mounted) return;
      setState(() {
        _reminder = data.reminder;
        _swapAlert = data.swapAlert;
      });
    } catch (_) {
      // Mantém valores padrão; não bloqueia o perfil.
    }
  }

  Future<void> _setReminder(bool value) async {
    setState(() => _reminder = value);
    try {
      await _preferences.update(
        PreferencesData(reminder: value, swapAlert: _swapAlert),
      );
    } catch (_) {
      // Mantém a escolha local; não bloqueia o perfil.
    }
  }

  Future<void> _setSwapAlert(bool value) async {
    setState(() => _swapAlert = value);
    try {
      await _preferences.update(
        PreferencesData(reminder: _reminder, swapAlert: value),
      );
    } catch (_) {
      // Mantém a escolha local; não bloqueia o perfil.
    }
  }

  Future<void> _confirmSignOut() async {
    final confirmed = await showCucoSignOutSheet(context);
    if (confirmed == true && mounted) widget.onSignOut();
  }

  @override
  Widget build(BuildContext context) {
    return KeyedSubtree(
      key: const Key('admin_profile'),
      child: AppScaffold(
        title: 'Perfil',
        body: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              ProfileIdentity(
                name: widget.user.name,
                email: widget.user.email,
                roleLabel: 'Administrador',
                avatarKey: const Key('admin_profile_avatar'),
              ),
              const Gap.xl(),
              SettingsCard(
                reminder: _reminder,
                swapAlert: _swapAlert,
                onReminderChanged: _setReminder,
                onSwapAlertChanged: _setSwapAlert,
              ),
              const Gap.lg(),
              AppButton.secondary(
                key: const Key('admin_sign_out'),
                label: 'Sair da conta',
                icon: Icons.logout,
                onPressed: _confirmSignOut,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
