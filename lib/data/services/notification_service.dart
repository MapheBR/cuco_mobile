import '../../core/network/api_client.dart';

/// Dado de domínio de uma notificação, sem depender de Widgets.
class NoticeData {
  const NoticeData({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    required this.unread,
  });

  final String id;
  final String title;
  final String body;
  final String type;
  final bool unread;

  factory NoticeData.fromJson(Map<String, dynamic> json) => NoticeData(
    id: '${json['id']}',
    title: '${json['title']}',
    body: '${json['body']}',
    type: '${json['type']}',
    unread: json['read'] == false,
  );
}

class NotificationSnapshot {
  const NotificationSnapshot({required this.items, required this.unreadCount});

  final List<NoticeData> items;
  final int unreadCount;
}

/// Notificações reais do MockServer.
class NotificationService {
  const NotificationService(this._client);

  final ApiClient _client;

  Future<NotificationSnapshot> list() async {
    final json = await _client.get('/notifications');
    final raw = (json['items'] as List? ?? const <Object>[])
        .whereType<Map<String, dynamic>>()
        .map(NoticeData.fromJson)
        .toList(growable: false);
    return NotificationSnapshot(
      items: raw,
      unreadCount: json['unreadCount'] as int? ?? raw.length,
    );
  }

  Future<int> markAllRead() async {
    final json = await _client.patch('/notifications/read');
    return json['unreadCount'] as int? ?? 0;
  }
}
