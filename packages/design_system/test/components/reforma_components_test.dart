import 'package:cuco_design_system/cuco_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../test_helpers.dart';

const _shift = ShiftViewData(
  id: 'r-1',
  title: 'Recepção — Turno da manhã',
  sector: 'Recepção',
  dateLabel: '28 nov',
  timeLabel: '08:00 – 16:00',
  statusLabel: 'Confirmada',
  status: ShiftStatus.confirmed,
);

void main() {
  group('Reforma components', () {
    testWidgets('NextShiftHero shows the day, time and status', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        wrap(
          NextShiftHero(
            shift: _shift,
            dayLabel: '28',
            dateLabel: 'quinta, novembro',
            onTap: () => taps++,
          ),
        ),
      );

      expect(find.text('28'), findsOneWidget);
      expect(find.text('08:00 – 16:00'), findsOneWidget);
      expect(find.text('Confirmada'), findsOneWidget);
      await tester.tap(find.byType(NextShiftHero));
      await tester.pumpAndSettle();
      expect(taps, 1);
    });

    testWidgets('StatStrip renders three metrics without a card', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(const StatStrip(total: '6', confirmed: '3', hours: '48h')),
      );

      expect(find.text('6'), findsOneWidget);
      expect(find.text('3'), findsOneWidget);
      expect(find.text('48h'), findsOneWidget);
      expect(find.byType(Card), findsNothing);
    });

    testWidgets('ShiftTimelineTile splits start and end times', (tester) async {
      await tester.pumpWidget(wrap(const ShiftTimelineTile(shift: _shift)));

      expect(find.text('08:00'), findsOneWidget);
      expect(find.text('16:00'), findsOneWidget);
      expect(find.text('Recepção — Turno da manhã'), findsOneWidget);
    });

    testWidgets('AuthBackdrop renders the form and stable keys', (tester) async {
      await tester.pumpWidget(
        wrap(
          AuthBackdrop(
            isFlying: false,
            birdKey: const Key('login_bird'),
            logoKey: const Key('login_logo'),
            child: const AuthHeadline(),
          ),
        ),
      );

      expect(find.byKey(const Key('login_bird')), findsOneWidget);
      expect(find.byKey(const Key('login_logo')), findsOneWidget);
      expect(find.text('Seu turno começa aqui.'), findsOneWidget);
    });

    testWidgets('AuthBackdrop survives a 1x1 constraint without overflow', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: const SizedBox(
            width: 1,
            height: 1,
            child: AuthBackdrop(child: AuthHeadline()),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 32));

      expect(tester.takeException(), isNull);
    });

    test('CucoMarkPainter onDark variant repaints', () {
      expect(
        const CucoMarkPainter(onDark: true).shouldRepaint(
          const CucoMarkPainter(onDark: false),
        ),
        isTrue,
      );
    });
  });
}
