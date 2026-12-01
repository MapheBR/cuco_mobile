import 'package:cuco_design_system/cuco_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('não mostra disponibilidade e qualquer candidato pode ser escolhido', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => ElevatedButton(
            onPressed: () => showSwapRequestSheet(
              context: context,
              candidates: const [
                SwapCandidate(id: 'CM', name: 'Carlos Mendes', initials: 'CM'),
                SwapCandidate(id: 'JS', name: 'Julia Santos', initials: 'JS'),
              ],
            ),
            child: const Text('abrir'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();

    expect(find.text('Disponível'), findsNothing);
    expect(find.text('Conflito no dia'), findsNothing);

    // Candidato "sem conflito" inicialmente: escolha sempre possível.
    await tester.tap(find.text('Julia Santos'));
    await tester.pump();
    expect(find.text('Julia Santos'), findsOneWidget);
  });
}
