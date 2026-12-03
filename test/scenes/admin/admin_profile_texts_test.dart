import 'package:cuco_design_system/cuco_design_system.dart';
import 'package:cuco_mobile/data/models/user.dart';
import 'package:cuco_mobile/scenes/admin/admin_profile_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('D-06 perfil com email e cargo separados', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: AdminProfileView(
            user: const User(
              id: 'user-3',
              name: 'Marcos Moraes',
              email: 'marcos@cuco.com.br',
              role: 'admin',
            ),
            onSignOut: () {},
          ),
        ),
      ),
    );

    expect(find.text('Marcos Moraes'), findsOneWidget);
    expect(find.text('marcos@cuco.com.br'), findsOneWidget);
    expect(find.text('Administrador'), findsOneWidget);
    expect(find.textContaining('\n'), findsNothing);
  });
}
