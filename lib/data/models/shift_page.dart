import 'shift.dart';

/// Paginated response of `GET /api/v1/shifts`.
class ShiftPage {
  const ShiftPage({
    required this.items,
    required this.page,
    required this.perPage,
    required this.total,
    required this.totalPages,
  });

  final List<Shift> items;
  final int page;
  final int perPage;
  final int total;
  final int totalPages;

  bool get isEmpty => items.isEmpty;

  factory ShiftPage.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];
    final items = rawItems is List
        ? rawItems
            .whereType<Map>()
            .map(
              (item) => Shift.fromJson(Map<String, dynamic>.from(item)),
            )
            .toList()
        : <Shift>[];
    return ShiftPage(
      items: items,
      page: (json['page'] as num?)?.toInt() ?? 1,
      perPage: (json['perPage'] as num?)?.toInt() ?? 20,
      total: (json['total'] as num?)?.toInt() ?? 0,
      totalPages: (json['totalPages'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'items': items.map((shift) => shift.toJson()).toList(),
        'page': page,
        'perPage': perPage,
        'total': total,
        'totalPages': totalPages,
      };
}
