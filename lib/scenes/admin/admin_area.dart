import 'package:cuco_design_system/cuco_design_system.dart';
import 'package:flutter/material.dart';

import '../../core/config/app_config.dart';
import '../../core/network/api_client.dart';
import '../../data/services/admin_service.dart';
import '../../data/services/notification_service.dart';
import '../../scenes/profile/profile_coordinator.dart';
import '../../shared/app_navigation_bar.dart';
import '../../shared/app_session.dart';
import 'admin_dashboard.dart';
import 'admin_employees_view.dart';
import 'admin_employees_view_model.dart';
import 'admin_profile_view.dart';
import 'admin_swaps_view.dart';

/// Area administrativa; rota so renderiza quando role servidor == admin.
class AdminArea extends StatefulWidget {
  const AdminArea({
    super.key,
    required this.session,
    this.adminService,
    this.unreadCountLoader,
    this.coordinator,
  });

  final AppSession session;
  final AdminService? adminService;
  final Future<int> Function()? unreadCountLoader;
  final ProfileCoordinator? coordinator;

  @override
  State<AdminArea> createState() => _AdminAreaState();
}

class _AdminAreaState extends State<AdminArea> {
  static const List<String> _labels = <String>[
    'Início',
    'Funcionários',
    'Trocas',
    'Perfil',
  ];
  static const List<IconData> _icons = <IconData>[
    Icons.home_outlined,
    Icons.list_alt_outlined,
    Icons.swap_horiz_outlined,
    Icons.person_outline,
  ];

  late final AdminEmployeesViewModel _viewModel;
  late final ProfileCoordinator _coordinator;
  int _index = 0;
  int _unreadCount = 0;

  @override
  void initState() {
    super.initState();
    final client = ApiClient(
      baseUrl: AppConfig.baseUrl,
      token: widget.session.token,
    );
    _viewModel = AdminEmployeesViewModel(
      service: widget.adminService ?? HttpAdminService(client),
    );
    _coordinator = widget.coordinator ?? const DefaultProfileCoordinator();
    _viewModel.load();
    _loadUnreadCount(client);
  }

  Future<void> _loadUnreadCount(ApiClient client) async {
    final loader = widget.unreadCountLoader;
    try {
      final count = loader == null
          ? (await NotificationService(client).list()).unreadCount
          : await loader();
      if (!mounted) return;
      setState(() => _unreadCount = count);
    } catch (_) {
      if (!mounted) return;
      setState(() => _unreadCount = 0);
    }
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  void _select(int index) => setState(() => _index = index);

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, _) {
        return AppScaffold(
          key: const Key('admin_shell'),
          title: 'CUCO',
          padded: false,
          actions: <Widget>[
            NotificationBell(
              key: const Key('admin_notifications'),
              unreadCount: _unreadCount,
              onTap: () {},
            ),
          ],
          bottom: AppNavigationBar(
            selectedIndex: _index,
            onDestinationSelected: _select,
            labels: _labels,
            icons: _icons,
          ),
          body: IndexedStack(
            index: _index,
            children: <Widget>[
              SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.screen,
                ),
                child: AdminDashboard(
                  summary: _viewModel.dashboard,
                  loading: _viewModel.dashboardLoading,
                  partial: _viewModel.dashboardPartial,
                ),
              ),
              AdminEmployeesView(
                viewModel: _viewModel,
                showDashboard: false,
                loadOnStart: false,
              ),
              AdminSwapsView(swaps: _viewModel.swaps),
              AdminProfileView(
                user: widget.session.user,
                onSignOut: _coordinator.goToLogin,
              ),
            ],
          ),
        );
      },
    );
  }
}
