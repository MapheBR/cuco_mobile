import 'package:cuco_mobile/data/services/notification_service.dart';
import 'package:cuco_mobile/scenes/attendance/attendance_coordinator.dart';
import 'package:cuco_mobile/scenes/attendance/attendance_view_model.dart';
import 'package:cuco_mobile/scenes/notifications/notifications_coordinator.dart';
import 'package:cuco_mobile/scenes/notifications/notifications_view_model.dart';
import 'package:cuco_mobile/scenes/splash/splash_coordinator.dart';
import 'package:cuco_mobile/scenes/splash/splash_view_model.dart';
import 'package:cuco_mobile/scenes/swaps/swaps_coordinator.dart';
import 'package:cuco_mobile/scenes/swaps/swaps_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes_prototype.dart';

class _NotificationsCoord implements NotificationsCoordinator {
  @override
  void goBack() {}
}

class _SwapsCoord implements SwapsCoordinator {
  @override
  void goBack() {}
}

class _AttendanceCoord implements AttendanceCoordinator {
  @override
  void goBack() {}
}

class _SplashCoord implements SplashCoordinator {
  int login = 0;
  int home = 0;

  @override
  void goToLogin() => login++;

  @override
  void goToHome() => home++;
}

void main() {
  group('ViewModels do protótipo funcional', () {
    testWidgets('notificações carregam do serviço e marcam como lidas', (
      tester,
    ) async {
      final vm = NotificationsViewModel(
        coordinator: _NotificationsCoord(),
        service: const FakeNotificationService(
          snapshot: NotificationSnapshot(
            items: [
              NoticeData(
                id: 'n1',
                title: 'Escala publicada',
                body: 'Sábado publicado.',
                type: 'shift',
                unread: true,
              ),
            ],
            unreadCount: 1,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(vm.notices.single.title, 'Escala publicada');
      expect(vm.unreadCount, 1);
      await vm.markAllRead();
      expect(vm.unreadCount, 0);
      expect(vm.notices.single.unread, isFalse);
    });

    testWidgets('trocas criam e cancelam pelo serviço', (tester) async {
      final vm = SwapsViewModel(
        coordinator: _SwapsCoord(),
        service: const FakeSwapService(),
      );
      await tester.pumpAndSettle();

      expect(vm.items, isEmpty);
      await vm.requestSwap('Carlos Mendes');
      expect(vm.items.single.subtitle, 'Para Carlos Mendes');
      expect(vm.lastRequest, contains('Carlos Mendes'));

      await vm.cancel(vm.items.single.id);
      expect(vm.items, isEmpty);
    });

    testWidgets('registro de ponto usa os dados do servidor', (tester) async {
      final vm = AttendanceViewModel(
        coordinator: _AttendanceCoord(),
        service: const FakeAttendanceService(),
      );
      await tester.pumpAndSettle();

      expect(vm.entryLabel, '08:00');
      await vm.registerExit();
      expect(vm.workedLabel, '8h00');
      expect(vm.message, contains('16:00'));
    });

    testWidgets('splash com sessão pula o login', (tester) async {
      final coordinator = _SplashCoord();
      final vm = SplashViewModel(
        coordinator: coordinator,
        duration: const Duration(milliseconds: 10),
        hasSession: true,
      );
      vm.start();
      await tester.pump(const Duration(milliseconds: 20));

      expect(coordinator.home, 1);
      expect(coordinator.login, 0);
      vm.dispose();
    });
  });
}
