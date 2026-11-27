import 'package:flutter/widgets.dart';

import 'swaps_coordinator.dart';
import 'swaps_view.dart';
import 'swaps_view_model.dart';

abstract final class SwapsFactory {
  static Widget make() => SwapsView(
        viewModel: SwapsViewModel(
          coordinator: const DefaultSwapsCoordinator(),
        ),
      );
}
