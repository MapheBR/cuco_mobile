import 'package:cuco_design_system/cuco_design_system.dart' hide ShiftStatus;
import 'package:cuco_mobile/data/models/admin_employee.dart';
import 'package:cuco_mobile/data/models/user.dart';
import 'package:cuco_mobile/data/services/admin_service.dart';
import 'package:cuco_mobile/data/services/notification_service.dart';
import 'package:cuco_mobile/scenes/admin/admin_area.dart';
import 'package:cuco_mobile/scenes/notifications/notifications_view.dart';
import 'package:cuco_mobile/shared/app_session.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('D-03 sino abre NotificationsView', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: AdminArea(
          session: const AppSession(
            token: 'mock-jwt-user-3',
            user: User(
              id: 'user-3',
              name: 'Marcos Moraes',
              email: 'marcos@cuco.com.br',
              role: 'admin',
            ),
          ),
          adminService: _NoEmployeesAdminService(),
          notificationsLoader: () async => const NotificationSnapshot(
            items: <NoticeData>[
              NoticeData(
                id: 'notice-1',
                title: 'TituloNotificacao',
                body: 'CorpoNotificacao',
                type: 'info',
                unread: true,
              ),
            ],
            unreadCount: 1,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('admin_notifications')));
    await tester.pumpAndSettle();

    expect(find.byType(NotificationsView), findsOneWidget);
    expect(find.text('Notificações'), findsWidgets);
  });
}

class _NoEmployeesAdminService implements AdminService {
  @override
  Future<AdminEmployeePage> listEmployees() async =>
      const AdminEmployeePage(items: <AdminEmployee>[], total: 0);

  @override
  Future<AdminEmployee> employee(String id) async => throw UnimplementedError();
}
