import 'package:flutter/widgets.dart';

import '../../core/config/app_config.dart';
import '../../core/network/api_client.dart';
import '../../data/services/notification_service.dart';
import '../../shared/app_session.dart';
import 'notifications_coordinator.dart';
import 'notifications_view.dart';
import 'notifications_view_model.dart';

abstract final class NotificationsFactory {
  static Widget make() => NotificationsView(
    viewModel: NotificationsViewModel(
      coordinator: const DefaultNotificationsCoordinator(),
      service: NotificationService(
        ApiClient(baseUrl: AppConfig.baseUrl, token: appSession.value?.token),
      ),
    ),
  );
}
