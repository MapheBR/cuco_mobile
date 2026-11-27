import 'package:flutter/widgets.dart';

import 'notifications_coordinator.dart';
import 'notifications_view.dart';
import 'notifications_view_model.dart';

abstract final class NotificationsFactory {
  static Widget make() => NotificationsView(
        viewModel: NotificationsViewModel(
          coordinator: const DefaultNotificationsCoordinator(),
        ),
      );
}
