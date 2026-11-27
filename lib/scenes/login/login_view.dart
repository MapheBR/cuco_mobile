import 'package:cuco_design_system/cuco_design_system.dart';
import 'package:flutter/material.dart';

import 'login_view_model.dart';

/// Login screen: only renders state and forwards user events to the ViewModel.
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
        final theme = Theme.of(context);
        final semantic = context.semanticColors;

        return AppScaffold(
          showAppBar: false,
          body: Center(
            child: SingleChildScrollView(
              child: AutofillGroup(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const CucoFlyingBird(
                      key: Key('login_bird'),
                      size: 140,
                    ),
                    const CucoLogo(key: Key('login_logo'), size: 92),
                    const Gap.xl(),
                    Text('Bem-vindo de volta', style: theme.textTheme.headlineMedium),
                    const Gap.xs(),
                    Text(
                      'Acesse suas escalas CUCO',
                      style: theme.textTheme.bodyMedium
                          ?.copyWith(color: semantic.muted),
                    ),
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
                          style: theme.textTheme.bodySmall
                              ?.copyWith(color: semantic.cancelled),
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
            ),
          ),
        );
      },
    );
  }
}
