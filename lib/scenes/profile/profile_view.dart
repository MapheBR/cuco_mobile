import 'package:cuco_design_system/cuco_design_system.dart';
import 'package:flutter/material.dart';

import 'profile_view_model.dart';

/// Profile scene v4: name only, preference switches and a confirmed sign-out.
class ProfileView extends StatefulWidget {
  const ProfileView({required this.viewModel, super.key});

  final ProfileViewModel viewModel;

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  bool _reminder = true;
  bool _swapAlert = true;

  Future<void> _confirmSignOut() async {
    final confirmed = await showCucoConfirmSheet(
      context: context,
      title: 'Sair da conta?',
      message:
          'Você precisará entrar de novo para ver suas escalas. Notificações pendentes serão mantidas.',
      confirmLabel: 'Sair',
      danger: true,
    );
    if (confirmed == true && mounted) widget.viewModel.signOut();
  }

  @override
  void dispose() {
    widget.viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.viewModel,
      builder: (context, _) {
        final vm = widget.viewModel;
        final theme = Theme.of(context);

        return AppScaffold(
          title: 'Perfil',
          leading: IconButton(
            key: const Key('profile_back'),
            icon: const Icon(Icons.arrow_back),
            tooltip: 'Voltar',
            onPressed: vm.back,
          ),
          body: SingleChildScrollView(
            child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Gap.lg(),
              Center(
                child: AppAvatar(
                  key: const Key('profile_avatar'),
                  name: vm.user.name,
                  size: 76,
                ),
              ),
              const Gap.md(),
              Text(
                vm.user.name,
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineMedium?.copyWith(fontSize: 21),
              ),
              const Gap.xxs(),
              Text(
                '${vm.user.email} · Colaboradora',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: context.semanticColors.muted,
                ),
              ),
              const Gap.xl(),
              SettingsCard(
                reminder: _reminder,
                swapAlert: _swapAlert,
                onReminderChanged: (value) =>
                    setState(() => _reminder = value),
                onSwapAlertChanged: (value) =>
                    setState(() => _swapAlert = value),
                onPrivacy: () {},
                onHelp: () {},
              ),
              const Gap.lg(),
              AppButton.secondary(
                key: const Key('profile_sign_out'),
                label: 'Sair da conta',
                icon: Icons.logout,
                isLoading: vm.isLoading,
                onPressed: _confirmSignOut,
              ),
            ],
            ),
          ),
        );
      },
    );
  }
}
