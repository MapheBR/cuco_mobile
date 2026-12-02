import 'package:cuco_design_system/cuco_design_system.dart';
import 'package:cuco_mobile/data/services/password_recovery_service.dart';
import 'package:cuco_mobile/scenes/forgot_password/forgot_password_coordinator.dart';
import 'package:cuco_mobile/scenes/forgot_password/forgot_password_view.dart';
import 'package:cuco_mobile/scenes/forgot_password/forgot_password_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _Recovery implements PasswordRecoveryService {
  @override
  Future<String> request(String email) async => 'link enviado';
}

class _Coord implements ForgotPasswordCoordinator {
  @override
  void goBack() {}

  @override
  void goToLogin() {}
}

void main() {
  testWidgets('LinkSentView nao duplica o titulo Recuperar senha', (
    tester,
  ) async {
    final vm = ForgotPasswordViewModel(
      coordinator: _Coord(),
      recovery: _Recovery(),
    );
    vm.onEmailChanged('ana@cuco.com.br');
    await vm.submit();
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light(), home: ForgotPasswordView(viewModel: vm)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Recuperar senha'), findsOneWidget);
  });
}
