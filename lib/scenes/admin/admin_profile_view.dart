import 'package:cuco_design_system/cuco_design_system.dart';
import 'package:flutter/material.dart';

import '../../data/models/user.dart';

/// Perfil do administrador; dados vem da sessao do servidor.
class AdminProfileView extends StatelessWidget {
  const AdminProfileView({
    super.key,
    required this.user,
    required this.onSignOut,
  });

  final User user;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return KeyedSubtree(
      key: const Key('admin_profile'),
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen),
          children: <Widget>[
            const Gap.lg(),
            Center(
              child: AppAvatar(name: user.name, size: 76),
            ),
            const Gap.md(),
            Text(
              user.name,
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineMedium?.copyWith(fontSize: 21),
            ),
            const Gap.xxs(),
            Text(
              user.email,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: context.semanticColors.muted,
              ),
            ),
            const Gap.xxs(),
            Text(
              'Administrador',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: context.semanticColors.muted,
              ),
            ),
            const Gap.xl(),
            AppButton.secondary(
              key: const Key('admin_sign_out'),
              label: 'Sair',
              icon: Icons.logout,
              onPressed: onSignOut,
            ),
          ],
        ),
      ),
    );
  }
}
