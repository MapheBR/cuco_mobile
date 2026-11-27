import 'package:cuco_design_system/cuco_design_system.dart';
import 'package:flutter/material.dart';

import 'login_view_model.dart';

/// Login screen: the mascot owns the stage, the form stays quiet and
/// scannable. Only renders state and forwards events to the ViewModel.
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
          birdKey: const Key('login_bird'),
          logoKey: const Key('login_logo'),
          child: AutofillGroup(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const AuthHeadline(),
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
                if (vm.errorMessage != null) ...[
                  const Gap.md(),
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      vm.errorMessage!,
                      key: const Key('login_error'),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: semantic.cancelled,
                          ),
                    ),
                  ),
                ],
                const Gap.xl(),
                AppButton(
                  key: const Key('login_submit'),
                  label: 'Entrar',
                  icon: Icons.login,
                  isLoading: vm.isLoading,
                  onPressed: vm.canSubmit ? vm.submit : null,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
