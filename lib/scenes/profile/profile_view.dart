import 'package:cuco_design_system/cuco_design_system.dart';
import 'package:flutter/material.dart';

import 'profile_view_model.dart';

/// Profile screen with collaborator data and sign-out action.
class ProfileView extends StatefulWidget {
  const ProfileView({required this.viewModel, super.key});

  final ProfileViewModel viewModel;

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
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
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Gap.lg(),
              Center(
                child: AppAvatar(
                  key: const Key('profile_avatar'),
                  name: vm.user.name,
                  size: 88,
                ),
              ),
              const Gap.md(),
              Text(
                vm.user.name,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge,
              ),
              Text(
                vm.user.email,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: context.semanticColors.muted,
                ),
              ),
              const Gap.xl(),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    children: [
                      _InfoRow(label: 'ID', value: vm.user.id),
                      const EmptyDivider(),
                      _InfoRow(
                        label: 'Perfil',
                        value: vm.user.isManager ? 'Gestor' : 'Colaborador',
                      ),
                    ],
                  ),
                ),
              ),
              const Gap.xl(),
              AppButton.secondary(
                key: const Key('profile_sign_out'),
                label: 'Sair da conta',
                icon: Icons.logout,
                isLoading: vm.isLoading,
                onPressed: vm.signOut,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: context.semanticColors.muted,
          ),
        ),
        Text(value, style: theme.textTheme.titleSmall),
      ],
    );
  }
}
