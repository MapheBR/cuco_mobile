import 'package:cuco_design_system/cuco_design_system.dart';
import 'package:cuco_mobile/data/services/swap_service.dart';
import 'package:cuco_mobile/scenes/admin/admin_swaps_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'D-01 status de troca traduzido e desconhecidos preservados',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(
            body: AdminSwapsView(
            swaps: const <SwapData>[
              SwapData(
                id: 'swap-1',
                title: 'TrocaA',
                subtitle: 'SubtituloA',
                status: 'awaiting',
              ),
              SwapData(
                id: 'swap-2',
                title: 'TrocaB',
                subtitle: 'SubtituloB',
                status: 'accepted',
              ),
              SwapData(
                id: 'swap-3',
                title: 'TrocaC',
                subtitle: 'SubtituloC',
                status: 'desconhecido',
              ),
            ],
          ),
        ),
        ),
      );

      expect(find.textContaining('Aguardando'), findsOneWidget);
      expect(find.textContaining('Aceita'), findsOneWidget);
      expect(find.textContaining('desconhecido'), findsOneWidget);
      expect(find.textContaining('awaiting'), findsNothing);
      expect(find.textContaining('accepted'), findsNothing);
    },
  );
}
