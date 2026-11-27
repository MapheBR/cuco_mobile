/// Status of a shift as defined by `docs/03-api-contracts.md`.
enum ShiftStatus {
  confirmed,
  pending,
  cancelled;

  factory ShiftStatus.fromJson(String value) {
    return ShiftStatus.values.firstWhere(
      (status) => status.name == value.toLowerCase(),
      orElse: () => ShiftStatus.cancelled,
    );
  }

  String get wireValue => name;

  /// pt-BR label used by the UI through the ViewModel.
  String get label => switch (this) {
        ShiftStatus.confirmed => 'Confirmada',
        ShiftStatus.pending => 'Pendente',
        ShiftStatus.cancelled => 'Cancelada',
      };
}

/// Immutable DTO mirroring one item of `GET /api/v1/shifts`.
class Shift {
  const Shift({
    required this.id,
    required this.title,
    required this.sector,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.status,
    required this.collaboratorId,
    required this.collaboratorName,
    required this.notes,
    required this.createdAt,
  });

  final String id;
  final String title;
  final String sector;

  /// `YYYY-MM-DD`, exactly as returned by the API.
  final String date;

  /// `HH:mm`, exactly as returned by the API.
  final String startTime;
  final String endTime;
  final ShiftStatus status;
  final String collaboratorId;
  final String collaboratorName;
  final String? notes;
  final String createdAt;

  factory Shift.fromJson(Map<String, dynamic> json) {
    return Shift(
      id: '${json['id'] ?? ''}',
      title: '${json['title'] ?? ''}',
      sector: '${json['sector'] ?? ''}',
      date: '${json['date'] ?? ''}',
      startTime: '${json['startTime'] ?? ''}',
      endTime: '${json['endTime'] ?? ''}',
      status: ShiftStatus.fromJson('${json['status'] ?? 'pending'}'),
      collaboratorId: '${json['collaboratorId'] ?? ''}',
      collaboratorName: '${json['collaboratorName'] ?? ''}',
      notes: json['notes'] == null ? null : '${json['notes']}',
      createdAt: '${json['createdAt'] ?? ''}',
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'title': title,
        'sector': sector,
        'date': date,
        'startTime': startTime,
        'endTime': endTime,
        'status': status.wireValue,
        'collaboratorId': collaboratorId,
        'collaboratorName': collaboratorName,
        'notes': notes,
        'createdAt': createdAt,
      };

  Shift copyWith({
    String? id,
    String? title,
    String? sector,
    String? date,
    String? startTime,
    String? endTime,
    ShiftStatus? status,
    String? collaboratorId,
    String? collaboratorName,
    String? notes,
    String? createdAt,
  }) {
    return Shift(
      id: id ?? this.id,
      title: title ?? this.title,
      sector: sector ?? this.sector,
      date: date ?? this.date,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      status: status ?? this.status,
      collaboratorId: collaboratorId ?? this.collaboratorId,
      collaboratorName: collaboratorName ?? this.collaboratorName,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
