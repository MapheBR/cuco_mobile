import 'package:cuco_design_system/cuco_design_system.dart';
import 'package:flutter/material.dart';

import 'forgot_password_view_model.dart';
import 'link_sent_view.dart';

/// Password recovery scene with a neutral confirmation message.
class ForgotPasswordView extends StatefulWidget {
  const ForgotPasswordView({required this.viewModel, super.key});

  final ForgotPasswordViewModel viewModel;

  @override
  State<ForgotPasswordView> createState() => _ForgotPasswordViewState();
}

class _ForgotPasswordViewState extends State<ForgotPasswordView> {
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
        return AppScaffold(
          title: 'Recuperar senha',
          leading: IconButton(
            key: const Key('forgot_back'),
            icon: const Icon(Icons.arrow_back),
            tooltip: 'Voltar',
            onPressed: vm.back,
          ),
          body: vm.sent
              ? LinkSentView(
                  key: const Key('link_sent_view'),
                  email: vm.sentEmail,
                  resendIn: vm.resendIn,
                  onResend: vm.resend,
                  onBackToLogin: vm.goToLogin,
                )
              : SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Esqueceu a senha?',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const Gap.xs(),
                      Text(
                        'Informe seu e-mail e enviaremos um link para criar uma nova senha.',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const Gap.xl(),
                      AppTextField(
                        key: const Key('forgot_email'),
                        label: 'E-mail',
                        keyboardType: TextInputType.emailAddress,
                        errorText: vm.emailError,
                        onChanged: vm.onEmailChanged,
                      ),
                      const Gap.lg(),
                      AppButton(
                        key: const Key('forgot_submit'),
                        label: 'Enviar link',
                        isLoading: vm.isLoading,
                        onPressed: vm.submit,
                      ),
                    ],
                  ),
                ),
        );
      },
    );
  }
}
