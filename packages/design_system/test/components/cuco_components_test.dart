import 'package:cuco_design_system/cuco_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../test_helpers.dart';

const _shift = ShiftViewData(
  id: 'shift-001',
  title: 'Recepção — Turno da manhã',
  sector: 'Recepção',
  dateLabel: '28 nov',
  timeLabel: '08:00 – 16:00',
  statusLabel: 'Confirmada',
  status: ShiftStatus.confirmed,
);

void main() {
  group('CUCO components', () {
    testWidgets('CucoLogo renders the wordmark by default', (tester) async {
      await tester.pumpWidget(wrap(const CucoLogo(size: 100)));

      expect(find.text('CUCO'), findsOneWidget);
      expect(find.byType(CustomPaint), findsWidgets);
    });

    testWidgets('CucoLogo can hide the wordmark', (tester) async {
      await tester.pumpWidget(
        wrap(const CucoLogo(size: 60, showWordmark: false)),
      );

      expect(find.text('CUCO'), findsNothing);
      expect(find.byType(CustomPaint), findsWidgets);
    });

    testWidgets('CucoFlyingBird renders without animation when stopped', (
      tester,
    ) async {
      await tester.pumpWidget(wrap(const CucoFlyingBird(size: 90, isFlying: false)));

      expect(find.byType(CustomPaint), findsWidgets);
      expect(find.byType(CucoFlyingBird), findsOneWidget);
    });

    testWidgets('ShiftStatusChip shows the supplied label', (tester) async {
      await tester.pumpWidget(
        wrap(
          const ShiftStatusChip(
            status: ShiftStatus.pending,
            label: 'Pendente',
          ),
        ),
      );

      expect(find.text('Pendente'), findsOneWidget);
    });

    testWidgets('ShiftCard renders data and forwards taps', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        wrap(ShiftCard(shift: _shift, onTap: () => taps++)),
      );

      expect(find.text('Recepção — Turno da manhã'), findsOneWidget);
      expect(find.text('08:00 – 16:00'), findsOneWidget);
      await tester.tap(find.byType(ShiftCard));
      await tester.pumpAndSettle();
      expect(taps, 1);
    });

    testWidgets('ShiftCard with null callback is not interactive', (
      tester,
    ) async {
      await tester.pumpWidget(wrap(const ShiftCard(shift: _shift)));

      final card = tester.widget<ShiftCard>(find.byType(ShiftCard));
      expect(card.onTap, isNull);
    });

    testWidgets('ShiftSummaryCard renders all metrics', (tester) async {
      await tester.pumpWidget(
        wrap(
          const ShiftSummaryCard(
            total: '6',
            confirmed: '3',
            hours: '48h',
            monthLabel: 'Novembro 2026',
          ),
        ),
      );

      expect(find.text('6'), findsOneWidget);
      expect(find.text('3'), findsOneWidget);
      expect(find.text('48h'), findsOneWidget);
      expect(find.text('Novembro 2026'), findsOneWidget);
    });

    testWidgets('ShiftFilterBar fires onChanged', (tester) async {
      ShiftFilter? selected;
      await tester.pumpWidget(
        wrap(
          ShiftFilterBar(
            selected: ShiftFilter.all,
            onChanged: (value) => selected = value,
          ),
        ),
      );

      await tester.tap(find.byKey(const Key('shift_filter_confirmed')));
      await tester.pumpAndSettle();

      expect(selected, ShiftFilter.confirmed);
    });

    test('ShiftViewData.copyWith keeps the original unchanged', () {
      final updated = _shift.copyWith(title: 'Novo título');

      expect(identical(_shift, updated), isFalse);
      expect(_shift.title, 'Recepção — Turno da manhã');
      expect(updated.title, 'Novo título');
    });

    test('ShiftFilter maps to the matching status', () {
      expect(ShiftFilter.all.status, isNull);
      expect(ShiftFilter.confirmed.status, ShiftStatus.confirmed);
      expect(ShiftFilter.pending.status, ShiftStatus.pending);
      expect(ShiftFilter.cancelled.status, ShiftStatus.cancelled);
    });
  });
}
