/// Pure presentation helpers. Kept out of Views so they can be unit tested
/// and reused by every ViewModel — no locale initialization required.
abstract final class ShiftFormatter {
  static const List<String> _months = <String>[
    'janeiro',
    'fevereiro',
    'março',
    'abril',
    'maio',
    'junho',
    'julho',
    'agosto',
    'setembro',
    'outubro',
    'novembro',
    'dezembro',
  ];

  static const List<String> _weekdays = <String>[
    'segunda',
    'terça',
    'quarta',
    'quinta',
    'sexta',
    'sábado',
    'domingo',
  ];

  static const List<String> _shortMonths = <String>[
    'jan',
    'fev',
    'mar',
    'abr',
    'mai',
    'jun',
    'jul',
    'ago',
    'set',
    'out',
    'nov',
    'dez',
  ];

  /// "2026-11-28" -> "28 nov".
  static String dateLabel(String date) {
    final parts = date.split('-');
    if (parts.length != 3) return date;
    final day = int.tryParse(parts[2]);
    final month = int.tryParse(parts[1]);
    if (day == null || month == null || month < 1 || month > 12) return date;
    final dayLabel = day.toString().padLeft(2, '0');
    return '$dayLabel ${_shortMonths[month - 1]}';
  }

  /// "Novembro 2026".
  static String monthLabel([DateTime? now]) {
    final date = now ?? DateTime.now();
    final name = _months[date.month - 1];
    final capitalized = name[0].toUpperCase() + name.substring(1);
    return '$capitalized ${date.year}';
  }

  /// "2026-11-28" -> DateTime at local midnight, or null when invalid.
  static DateTime? parseDate(String date) => DateTime.tryParse(date);

  /// "quinta, 27 de novembro".
  static String fullDayLabel(DateTime date) {
    final month = _months[date.month - 1];
    return '${_weekdays[date.weekday - 1]}, ${date.day} de $month';
  }

  /// "quinta, novembro" — compact label used by the next-shift hero.
  static String weekdayAndMonth(DateTime date) =>
      '${_weekdays[date.weekday - 1]}, ${_months[date.month - 1]}';

  /// "08:00" + "16:00" -> "08:00 – 16:00".
  static String timeRange(String start, String end) => '$start – $end';

  /// "48h" (or "24,5h" when fractional).
  static String hours(double value) {
    if (value == value.roundToDouble()) return '${value.round()}h';
    final formatted = value.toStringAsFixed(1).replaceAll('.', ',');
    return '${formatted}h';
  }

  /// Difference in hours between two `HH:mm` strings.
  static double hoursBetween(String start, String end) {
    final from = _parseTime(start);
    final to = _parseTime(end);
    if (from == null || to == null) return 0;
    var minutes = to - from;
    if (minutes < 0) minutes += 24 * 60;
    return minutes / 60;
  }

  /// Fraction of a shift already elapsed (0..1) at [now].
  static double timeFraction(
    String start,
    String end, {
    DateTime? now,
  }) {
    final from = _parseTime(start);
    final to = _parseTime(end);
    if (from == null || to == null) return 0;
    final current = now ?? DateTime.now();
    final minutes = current.hour * 60 + current.minute;
    var total = to - from;
    if (total <= 0) total += 24 * 60;
    var elapsed = minutes - from;
    if (elapsed < 0) elapsed += 24 * 60;
    return (elapsed / total).clamp(0.0, 1.0).toDouble();
  }

  static int? _parseTime(String value) {
    final parts = value.split(':');
    if (parts.length != 2) return null;
    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null || minute == null) return null;
    return hour * 60 + minute;
  }
}
