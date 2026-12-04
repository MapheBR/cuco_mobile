import 'package:cuco_design_system/cuco_design_system.dart';
import 'package:flutter/material.dart';

import '../../core/config/app_config.dart';
import '../../core/network/api_client.dart';
import '../../data/services/admin_service.dart';
import '../../data/services/notification_service.dart';
import '../../scenes/notifications/notifications_factory.dart';
import '../../scenes/profile/profile_coordinator.dart';
import '../../shared/app_navigation_bar.dart';
import '../../shared/shift_presentation.dart';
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
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _unreadCount = 0;
      });
    }
  }

  Future<NotificationSnapshot> _notificationSnapshot(ApiClient client) async {
    final notificationsLoader = widget.notificationsLoader;
    if (notificationsLoader != null) return notificationsLoader();
    final unreadCountLoader = widget.unreadCountLoader;
    if (unreadCountLoader != null) {
      return NotificationSnapshot(
        items: <NoticeData>[],
        unreadCount: await unreadCountLoader(),
      );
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
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => NotificationsFactory.make(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, _) {
        return Scaffold(
          key: const Key('admin_shell'),
          body: IndexedStack(
            index: _index,
            children: <Widget>[
              AppScaffold(
                title: 'CUCO',
                padded: false,
                actions: <Widget>[
                  NotificationBell(
                    key: const Key('admin_notifications'),
                    unreadCount: _unreadCount,
                    onTap: _showNotifications,
                  ),
                ],
                body: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screen,
                    AppSpacing.lg,
                    AppSpacing.screen,
                    AppSpacing.xxl,
                  ),
                  child: AdminDashboard(
                    summary: _viewModel.dashboard,
                    userName: widget.session.user.name,
                    loading: _viewModel.dashboardLoading,
                    partial: _viewModel.dashboardPartial,
                    upcomingShifts: _viewModel.upcomingShifts
                        .take(3)
                        .map(ShiftPresentation.toViewData)
                        .toList(growable: false),
                    onOpenEmployees: () => _select(1),
                    onOpenSwaps: () => _select(2),
                    onOpenProfile: () => _select(3),
                    onOpenShifts: () => _select(1),
                  ),
                ),
              ),
              AppScaffold(
                title: 'Funcionários',
                padded: false,
                body: AdminEmployeesView(
                  viewModel: _viewModel,
                  showDashboard: false,
                  loadOnStart: false,
                ),
              ),
              AppScaffold(
                title: 'Trocas',
                padded: false,
                body: AdminSwapsView(swaps: _viewModel.swaps),
              ),
              AdminProfileView(
                user: widget.session.user,
                token: widget.session.token,
                onSignOut: _coordinator.goToLogin,
              ),
            ],
          ),
          bottomNavigationBar: SafeArea(
            top: false,
            left: false,
            right: false,
            child: AppNavigationBar(
              selectedIndex: _index,
              onDestinationSelected: _select,
              labels: _labels,
              icons: _icons,
            ),
          ),
        );
      },
    );
  }
}
