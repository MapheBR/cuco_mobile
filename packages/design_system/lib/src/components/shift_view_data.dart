/// Filter options of the dashboard shift list.
enum ShiftFilter {
  all,
  confirmed,
  pending,
  cancelled;

  /// pt-BR label shown in the filter bar.
  String get label => switch (this) {
        ShiftFilter.all => 'Todas',
        ShiftFilter.confirmed => 'Confirmadas',
        ShiftFilter.pending => 'Pendentes',
        ShiftFilter.cancelled => 'Canceladas',
      };

  /// Maps a filter to the status it selects, or null for "all".
  ShiftStatus? get status => switch (this) {
        ShiftFilter.all => null,
        ShiftFilter.confirmed => ShiftStatus.confirmed,
        ShiftFilter.pending => ShiftStatus.pending,
        ShiftFilter.cancelled => ShiftStatus.cancelled,
      };
}

/// Visual status of a shift inside the design system.
///
/// The package never imports a domain model: the app maps its `Shift.status`
/// to this enum and passes already formatted strings to the widgets.
enum ShiftStatus { confirmed, pending, cancelled }

/// Immutable, presentation-ready data of one shift.
class ShiftViewData {
  const ShiftViewData({
    required this.id,
    required this.title,
    required this.sector,
    required this.dateLabel,
    required this.timeLabel,
    required this.statusLabel,
    required this.status,
    this.collaboratorName,
    this.notes,
  });

  final String id;
  final String title;
  final String sector;

  /// E.g. "28 nov" — formatted by the ViewModel.
  final String dateLabel;

  /// E.g. "08:00 – 16:00" — formatted by the ViewModel.
  final String timeLabel;
  final String statusLabel;
  final ShiftStatus status;
  final String? collaboratorName;
  final String? notes;

  /// Returns a new instance — never mutates the original.
  ShiftViewData copyWith({
    String? id,
    String? title,
    String? sector,
    String? dateLabel,
    String? timeLabel,
    String? statusLabel,
    ShiftStatus? status,
    String? collaboratorName,
    String? notes,
  }) {
    return ShiftViewData(
      id: id ?? this.id,
      title: title ?? this.title,
      sector: sector ?? this.sector,
      dateLabel: dateLabel ?? this.dateLabel,
      timeLabel: timeLabel ?? this.timeLabel,
      statusLabel: statusLabel ?? this.statusLabel,
      status: status ?? this.status,
      collaboratorName: collaboratorName ?? this.collaboratorName,
      notes: notes ?? this.notes,
    );
  }
}
