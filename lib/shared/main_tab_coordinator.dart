import 'package:flutter/foundation.dart';

/// Aba selecionada, compartilhada entre o shell e os coordinators.
final ValueNotifier<int> activeTab = ValueNotifier<int>(MainTabs.home);

/// Índices e rotas das quatro abas principais do app.
abstract final class MainTabs {
  static const int home = 0;
  static const int shifts = 1;
  static const int swaps = 2;
  static const int profile = 3;

  /// Usado para interpretar deep links e manter a ordem das abas.
  static const List<String> routes = <String>[
    '/home',
    '/shifts',
    '/swaps',
    '/profile',
  ];
}
