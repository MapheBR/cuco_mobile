import 'package:cuco_mobile/data/services/attendance_service.dart';
import 'package:cuco_mobile/data/services/notification_service.dart';
import 'package:cuco_mobile/data/services/password_recovery_service.dart';
import 'package:cuco_mobile/data/services/preference_service.dart';
import 'package:cuco_mobile/data/services/swap_service.dart';

/// Dublês dos serviços introduzidos no protótipo funcional.
/// Nenhum deles abre socket: os testes permanecem determinísticos.

class FakeNotificationService implements NotificationService {
  const FakeNotificationService({
    this.snapshot = const NotificationSnapshot(
      items: <NoticeData>[],
      unreadCount: 0,
    ),
  });

  final NotificationSnapshot snapshot;

  @override
  Future<NotificationSnapshot> list() async => snapshot;

  @override
  Future<int> markAllRead() async => 0;
}

class FakeSwapService implements SwapService {
  const FakeSwapService();

  @override
  Future<List<SwapData>> list() async => const <SwapData>[];

  @override
  Future<SwapData> create({
    required String title,
    required String subtitle,
  }) async => SwapData(
    id: 'swap-new',
    title: title,
    subtitle: subtitle,
    status: 'awaiting',
  );

  @override
  Future<void> cancel(String id) async {}
}

class FakeAttendanceService implements AttendanceService {
  const FakeAttendanceService();

  @override
  Future<AttendanceData> today() async => const AttendanceData(
    date: '2026-11-28',
    entry: '08:00',
    breakTime: '12:00',
    exit: '16:00',
    worked: '8h00',
    location: 'Recepção',
  );

  @override
  Future<AttendanceData> clock(String action, {String? time}) async =>
      AttendanceData(
        date: '2026-11-28',
        entry: '08:00',
        breakTime: action == 'break' ? '12:00' : null,
        exit: action == 'exit' ? '16:00' : null,
        worked: action == 'exit' ? '8h00' : null,
        location: 'Recepção',
      );
}

class FakePreferenceService implements PreferenceService {
  const FakePreferenceService();

  @override
  Future<PreferencesData> get() async =>
      const PreferencesData(reminder: true, swapAlert: true);

  @override
  Future<PreferencesData> update(PreferencesData value) async => value;
}

class FakePasswordRecoveryService implements PasswordRecoveryService {
  const FakePasswordRecoveryService();

  @override
  Future<String> request(String email) async =>
      'Se houver uma conta para este e-mail, enviamos um link.';
}
