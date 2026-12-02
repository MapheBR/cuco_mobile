import 'package:cuco_design_system/cuco_design_system.dart';
import 'package:flutter/material.dart';

import 'notifications_view_model.dart';

/// Notifications scene with unread dots and a "mark all read" action.
class NotificationsView extends StatefulWidget {
  const NotificationsView({required this.viewModel, super.key});

  final NotificationsViewModel viewModel;

  @override
  State<NotificationsView> createState() => _NotificationsViewState();
}

class _NotificationsViewState extends State<NotificationsView> {
  @override
  void dispose() {
    widget.viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.viewModel,
      builder: (context, _) {
        final vm = widget.viewModel;
        return AppScaffold(
          title: 'Notificações',
          leading: IconButton(
            key: const Key('notifications_back'),
            icon: const Icon(Icons.arrow_back),
            tooltip: 'Voltar',
            onPressed: vm.back,
          ),
          actions: [
            TextButton(
              onPressed: vm.unreadCount == 0 ? null : vm.markAllRead,
              child: const Text('Marcar lidas'),
            ),
          ],
          body: vm.errorMessage != null
              ? StateView.error(message: vm.errorMessage!, onRetry: vm.load)
              : ListView.builder(
                  itemCount: vm.notices.length,
                  itemBuilder: (context, index) {
                    final notice = vm.notices[index];
                    return NotificationTile(
                      key: Key('notice_${notice.id}'),
                      icon: notice.icon,
                      title: notice.title,
                      subtitle: notice.subtitle,
                      unread: notice.unread,
                    );
                  },
                ),
        );
      },
    );
  }
}
