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
    this.notificationsLoader,
    this.coordinator,
  });

  final AppSession session;
  final AdminService? adminService;
  final Future<int> Function()? unreadCountLoader;
  final Future<NotificationSnapshot> Function()? notificationsLoader;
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
  List<NoticeData> _notifications = <NoticeData>[];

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
    _loadNotifications(client);
  }

  Future<void> _loadNotifications(ApiClient client) async {
    try {
      final snapshot = await _notificationSnapshot(client);
      if (!mounted) return;
      setState(() {
        _unreadCount = snapshot.unreadCount;
        _notifications = snapshot.items;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _unreadCount = 0;
        _notifications = <NoticeData>[];
      });
    }
  }

  Future<NotificationSnapshot> _notificationSnapshot(ApiClient client) async {
    final notificationsLoader = widget.notificationsLoader;
    if (notificationsLoader != null) return notificationsLoader();
    final unreadCountLoader = widget.unreadCountLoader;
    if (unreadCountLoader != null) {
      return NotificationSnapshot(items: <NoticeData>[], unreadCount: await unreadCountLoader());
    }
    return NotificationService(client).list();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  void _select(int index) => setState(() => _index = index);

  void _showNotifications() {
    showModalBottomSheet<void>(
      context: context,
      builder: (context) => SafeArea(
        child: KeyedSubtree(
          key: const Key('admin_notifications_panel'),
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.screen),
            children: <Widget>[
              const SectionHeader(title: 'Notificações'),
              if (_notifications.isEmpty)
                const StateView.empty(message: 'Nenhuma notificação.')
              else
                for (final notification in _notifications)
                  ListTile(
                    leading: const Icon(Icons.notifications_none),
                    title: Text(notification.title),
                    subtitle: Text(notification.body),
                  ),
            ],
          ),
        ),
      ),
    );
  }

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
              onTap: _showNotifications,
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
