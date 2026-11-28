import 'app_navigator.dart';

/// Índices e rotas das quatro abas principais do app.
abstract final class MainTabs {
  static const int home = 0;
  static const int shifts = 1;
  static const int swaps = 2;
  static const int profile = 3;

  static const List<String> routes = <String>[
    '/home',
    '/shifts',
    '/swaps',
    '/profile',
  ];
}

/// Troca de aba sem empilhar telas: a pilha fica sempre com uma única rota,
/// então voltar do Perfil leva para fora do app, não para uma Home antiga.
class MainTabCoordinator {
  const MainTabCoordinator();

  void open(int index) {
    if (index < 0 || index >= MainTabs.routes.length) return;
    final navigator = AppNavigator.key.currentState;
    if (navigator == null) return;

    final route = MainTabs.routes[index];
    navigator.pushNamedAndRemoveUntil(route, (_) => false);
  }
}
