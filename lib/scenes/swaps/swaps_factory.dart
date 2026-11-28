import 'package:flutter/widgets.dart';

import '../../core/config/app_config.dart';
import '../../core/network/api_client.dart';
import '../../data/services/swap_service.dart';
import '../../shared/app_session.dart';
import 'swaps_coordinator.dart';
import 'swaps_view.dart';
import 'swaps_view_model.dart';

abstract final class SwapsFactory {
  static Widget make() => SwapsView(
    viewModel: SwapsViewModel(
      coordinator: const DefaultSwapsCoordinator(),
      service: SwapService(
        ApiClient(baseUrl: AppConfig.baseUrl, token: appSession.value?.token),
      ),
    ),
  );
}
