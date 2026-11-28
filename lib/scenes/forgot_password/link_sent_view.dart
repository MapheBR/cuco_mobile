import 'package:cuco_design_system/cuco_design_system.dart';
import 'package:flutter/material.dart';

/// Tela 04 do wireframe v6: confirmação neutra de envio do link.
/// Nunca revela se a conta existe.
class LinkSentView extends StatelessWidget {
  const LinkSentView({
    required this.email,
    required this.resendIn,
    required this.onResend,
    required this.onBackToLogin,
    super.key,
  });

  final String email;
  final int resendIn;
  final VoidCallback onResend;
  final VoidCallback onBackToLogin;

  @override
  Widget build(BuildContext context) {
    final canResend = resendIn == 0;
    final theme = Theme.of(context);

    return AppScaffold(
      title: 'Recuperar senha',
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Gap.lg(),
            Icon(
              Icons.mark_email_read_outlined,
              size: 48,
              color: context.semanticColors.confirmed,
            ),
            const Gap.lg(),
            Text('Verifique seu e-mail', style: theme.textTheme.headlineMedium),
            const Gap.sm(),
            Text(
              'Se houver uma conta para $email, o link chega em alguns minutos.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: context.semanticColors.muted,
              ),
            ),
            const Gap.xl(),
            OutlinedButton(
              key: const Key('link_sent_resend'),
              onPressed: canResend ? onResend : null,
              child: Text(
                canResend
                    ? 'Reenviar link'
                    : 'Reenviar em 0:${resendIn.toString().padLeft(2, '0')}',
              ),
            ),
            const Gap.md(),
            AppButton(
              key: const Key('link_sent_back'),
              label: 'Voltar ao login',
              onPressed: onBackToLogin,
            ),
          ],
        ),
      ),
    );
  }
}
