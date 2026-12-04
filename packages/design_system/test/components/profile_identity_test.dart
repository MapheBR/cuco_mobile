import 'package:cuco_design_system/cuco_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../test_helpers.dart';

void main() {
  testWidgets('renders name, email and role as separate texts', (tester) async {
    await tester.pumpWidget(
      wrap(
        const ProfileIdentity(
          name: 'Ana Ribeiro',
          email: 'ana@cuco.com.br',
          roleLabel: 'Colaborador',
          avatarKey: Key('profile_avatar'),
        ),
      ),
    );

    expect(find.text('Ana Ribeiro'), findsOneWidget);
    expect(find.text('ana@cuco.com.br'), findsOneWidget);
    expect(find.text('Colaborador'), findsOneWidget);
    expect(find.textContaining('\n'), findsNothing);
    expect(find.byKey(const Key('profile_avatar')), findsOneWidget);
  });
}
