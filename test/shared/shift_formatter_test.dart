import 'package:cuco_mobile/shared/shift_formatter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ShiftFormatter', () {
    test('dateLabel formats an ISO date in pt-BR', () {
      expect(ShiftFormatter.dateLabel('2026-11-28'), '28 nov');
    });

    test('dateLabel keeps invalid input untouched', () {
      expect(ShiftFormatter.dateLabel('todo-dia'), 'todo-dia');
    });

    test('monthLabel capitalizes the month', () {
      expect(
        ShiftFormatter.monthLabel(DateTime(2026, 11, 27)),
        'Novembro 2026',
      );
    });

    test('timeRange joins start and end', () {
      expect(ShiftFormatter.timeRange('08:00', '16:00'), '08:00 – 16:00');
    });

    test('hours renders whole and fractional values', () {
      expect(ShiftFormatter.hours(48), '48h');
      expect(ShiftFormatter.hours(24.5), '24,5h');
    });

    test('hoursBetween handles overnight shifts', () {
      expect(ShiftFormatter.hoursBetween('08:00', '16:00'), 8);
      expect(ShiftFormatter.hoursBetween('22:00', '06:00'), 8);
    });

    test('hoursBetween returns zero for invalid values', () {
      expect(ShiftFormatter.hoursBetween('xx', '06:00'), 0);
    });
  });
}
