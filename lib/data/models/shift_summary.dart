/// Response of `GET /api/v1/shifts/summary`.
class ShiftSummary {
  const ShiftSummary({
    required this.total,
    required this.confirmed,
    required this.pending,
    required this.cancelled,
    required this.totalHours,
    required this.weekHours,
  });

  final int total;
  final int confirmed;
  final int pending;
  final int cancelled;
  final double totalHours;
  final double weekHours;

  factory ShiftSummary.fromJson(Map<String, dynamic> json) {
    return ShiftSummary(
      total: (json['total'] as num?)?.toInt() ?? 0,
      confirmed: (json['confirmed'] as num?)?.toInt() ?? 0,
      pending: (json['pending'] as num?)?.toInt() ?? 0,
      cancelled: (json['cancelled'] as num?)?.toInt() ?? 0,
      totalHours: (json['totalHours'] as num?)?.toDouble() ?? 0,
      weekHours: (json['weekHours'] as num?)?.toDouble() ?? 0,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'total': total,
        'confirmed': confirmed,
        'pending': pending,
        'cancelled': cancelled,
        'totalHours': totalHours,
        'weekHours': weekHours,
      };
}
