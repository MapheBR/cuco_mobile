import 'package:cuco_design_system/cuco_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('sheet sem candidatos nao mostra nomes ficticios', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => ElevatedButton(
            onPressed: () => showSwapRequestSheet(
              context: context,
              candidates: const [],
            ),
            child: const Text('abrir'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();

    expect(find.text('Solicitar troca'), findsOneWidget);
    expect(
      find.text('Nenhum colega disponível para cobrir seu turno.'),
      findsOneWidget,
    );
    expect(find.text('Carlos Mendes'), findsNothing);
    expect(find.text('Julia Santos'), findsNothing);
  });
}
