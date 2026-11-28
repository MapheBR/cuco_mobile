import 'package:cuco_design_system/cuco_design_system.dart';
import 'package:flutter/material.dart';

import 'login_view_model.dart';

/// Login screen: a quiet wordmark above the sheet, form first. The flying
/// mascot now belongs to the splash. Only renders state and forwards events.
class LoginView extends StatefulWidget {
  const LoginView({required this.viewModel, super.key});

  final LoginViewModel viewModel;

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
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
        final semantic = context.semanticColors;

        return AuthBackdrop(
          logoKey: const Key('login_logo'),
          child: AutofillGroup(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const AuthHeadline(),
                if (vm.notice != null) ...[
                  const Gap.lg(),
                  Container(
                    key: const Key('session_expired_notice'),
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.errorContainer,
                      borderRadius: AppRadius.mdAll,
                    ),
                    child: Semantics(
                      liveRegion: true,
                      child: Text(
                        vm.notice!,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onErrorContainer,
                        ),
                      ),
                    ),
                  ),
                ],
                const Gap.xl(),
                AppTextField(
                  key: const Key('login_email'),
                  label: 'E-mail',
                  hint: 'voce@exemplo.com',
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  prefixIcon: Icons.mail_outline,
                  autofillHints: const [AutofillHints.email],
                  errorText: vm.emailError,
                  onChanged: vm.onEmailChanged,
                ),
                const Gap.md(),
                PasswordField(
                  key: const Key('login_password'),
                  errorText: vm.passwordError,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.password],
                  onChanged: vm.onPasswordChanged,
                ),
                if (vm.isLocked) ...[
                  const Gap.sm(),
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      'Bloqueio temporário: aguarde alguns minutos antes de tentar novamente.',
                      key: const Key('login_lockout'),
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: semantic.cancelled),
                    ),
                  ),
                ],
                if (vm.errorMessage != null) ...[
                  const Gap.md(),
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      vm.errorMessage!,
                      key: const Key('login_error'),
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: semantic.cancelled),
                    ),
                  ),
                ],
                const Gap.lg(),
                AppButton(
                  key: const Key('login_submit'),
                  label: 'Entrar',
                  icon: Icons.login,
                  isLoading: vm.isLoading,
                  onPressed: vm.canSubmit ? vm.submit : null,
                ),
                Align(
                  child: TextButton(
                    key: const Key('login_forgot'),
                    onPressed: vm.goToForgotPassword,
                    child: const Text('Esqueci minha senha'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
