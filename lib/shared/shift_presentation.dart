import 'package:cuco_design_system/cuco_design_system.dart' as ds;

import '../data/models/shift.dart';
import 'shift_formatter.dart';

/// Converte um `Shift` de domínio em DTO de apresentação do design system.
/// Centralizado para que Home, Escalas e Calendário usem o mesmo formato.
abstract final class ShiftPresentation {
  static ds.ShiftViewData toViewData(Shift shift) => ds.ShiftViewData(
    id: shift.id,
    title: shift.title,
    sector: shift.sector,
    dateLabel: ShiftFormatter.dateLabel(shift.date),
    timeLabel: ShiftFormatter.timeRange(shift.startTime, shift.endTime),
    statusLabel: shift.status.label,
    status: switch (shift.status) {
      ShiftStatus.confirmed => ds.ShiftStatus.confirmed,
      ShiftStatus.pending => ds.ShiftStatus.pending,
      ShiftStatus.cancelled => ds.ShiftStatus.cancelled,
    },
    collaboratorName: shift.collaboratorName,
    notes: shift.notes,
  );
}
