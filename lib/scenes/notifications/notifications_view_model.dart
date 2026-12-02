import 'package:flutter/material.dart';

import '../../data/services/notification_service.dart';
import '../../shared/app_events.dart';
import 'notifications_coordinator.dart';
import '../../core/network/api_exception.dart';

/// Presentation data of one notification.
class Notice {
  const Notice({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.unread,
  });

  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final bool unread;

  Notice copyWith({bool? unread}) => Notice(
    id: id,
    title: title,
    subtitle: subtitle,
    icon: icon,
    unread: unread ?? this.unread,
  );
}

class NotificationsViewModel extends ChangeNotifier {
  NotificationsViewModel({required this.coordinator, required this.service}) {
    load();
  }

  final NotificationsCoordinator coordinator;
  final NotificationService service;

  List<Notice> _notices = <Notice>[];
  int _unreadCount = 0;
  bool _isLoading = false;
  String? _errorMessage;

  List<Notice> get notices => List<Notice>.unmodifiable(_notices);
  int get unreadCount => _unreadCount;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  static IconData _iconFor(String type) => switch (type) {
    'swap' => Icons.swap_horiz,
    'attendance' => Icons.schedule,
    _ => Icons.calendar_month,
  };

  Future<void> load() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final snapshot = await service.list();
      _notices = snapshot.items
          .map(
            (item) => Notice(
              id: item.id,
              title: item.title,
              subtitle: item.body,
              icon: _iconFor(item.type),
              unread: item.unread,
            ),
          )
          .toList(growable: false);
      _unreadCount = snapshot.unreadCount;
    } on ApiException catch (error) {
      _errorMessage = error.message;
    } catch (_) {
      _errorMessage = 'Não foi possível carregar as notificações.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> markAllRead() async {
    try {
      _unreadCount = await service.markAllRead();
      _notices = _notices.map((n) => n.copyWith(unread: false)).toList();
      notifyListeners();
      notificationRevision.value++;
    } catch (_) {
      _errorMessage = 'Não foi possível marcar como lidas.';
      notifyListeners();
    }
  }

  void back() => coordinator.goBack();
}
