import 'package:flutter/material.dart';

import '../scenes/home/home_factory.dart';
import '../scenes/profile/profile_factory.dart';
import '../scenes/shifts/shifts_factory.dart';
import '../scenes/swaps/swaps_factory.dart';
import 'app_navigation_bar.dart';
import 'app_session.dart';
import 'main_tab_coordinator.dart';

/// Casca persistente das quatro abas principais.
///
/// As quatro telas são criadas uma única vez dentro do [IndexedStack]. Trocar
/// de aba só muda o índice: nada é animado, nada é destruído, e o estado de
/// cada tela (filtros, rolagem, dados carregados) é preservado. A barra fica
/// no `bottomNavigationBar` de um único Scaffold, então não pisca.
class MainShell extends StatefulWidget {
  const MainShell({
    required this.session,
    this.initialTab = MainTabs.home,
    List<Widget>? tabs,
    super.key,
  }) : _tabsOverride = tabs;

  final AppSession session;
  final int initialTab;

  /// Injectable in widget tests; production uses the four real scenes.
  final List<Widget>? _tabsOverride;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  late int _index;
  late final List<Widget> _tabs;

  @override
  void initState() {
    super.initState();
    _index = widget.initialTab.clamp(0, MainTabs.routes.length - 1);
    activeTab.addListener(_onActiveTab);
    _tabs =
        widget._tabsOverride ??
        <Widget>[
          HomeFactory.make(session: widget.session),
          ShiftsFactory.make(),
          SwapsFactory.make(),
          ProfileFactory.make(user: widget.session.user),
        ];
  }

  void _select(int index) {
    if (index == _index) return;
    setState(() => _index = index);
    activeTab.value = index;
  }

  void _onActiveTab() {
    if (activeTab.value != _index) setState(() => _index = activeTab.value);
  }

  @override
  void dispose() {
    activeTab.removeListener(_onActiveTab);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _tabs),
      bottomNavigationBar: SafeArea(
        top: false,
        left: false,
        right: false,
        child: AppNavigationBar(
          selectedIndex: _index,
          onDestinationSelected: _select,
        ),
      ),
    );
  }
}
