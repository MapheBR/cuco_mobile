import 'package:flutter/material.dart';

import 'notifications_coordinator.dart';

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
  NotificationsViewModel({required this.coordinator}) {
    _notices = <Notice>[
      const Notice(
        id: 'n1',
        title: 'Carlos aceitou sua troca',
        subtitle: 'Sábado 5 · Recepção · há 12 min',
        icon: Icons.check,
        unread: true,
      ),
      const Notice(
        id: 'n2',
        title: 'Nova escala publicada',
        subtitle: 'Dezembro · 6 turnos · há 1 h',
        icon: Icons.calendar_month,
        unread: true,
      ),
      const Notice(
        id: 'n3',
        title: 'Turno amanhã às 08:00',
        subtitle: 'Recepção · ontem, 18:00',
        icon: Icons.schedule,
        unread: true,
      ),
      const Notice(
        id: 'n4',
        title: 'Sua troca foi recusada',
        subtitle: 'Quarta 2 · sem cobertura · 2 dias',
        icon: Icons.close,
        unread: false,
      ),
    ];
  }

  final NotificationsCoordinator coordinator;
  List<Notice> _notices = <Notice>[];

  List<Notice> get notices => List<Notice>.unmodifiable(_notices);
  int get unreadCount => _notices.where((n) => n.unread).length;

  void markAllRead() {
    _notices = _notices.map((n) => n.copyWith(unread: false)).toList();
    notifyListeners();
  }

  void back() => coordinator.goBack();
}
