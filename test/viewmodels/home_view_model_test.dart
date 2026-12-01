import 'package:cuco_design_system/cuco_design_system.dart' as ds;
import 'package:cuco_mobile/data/models/shift.dart';
import 'package:cuco_mobile/data/models/shift_page.dart';
import 'package:cuco_mobile/data/services/attendance_service.dart';
import 'package:cuco_mobile/scenes/home/home_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes.dart';
import '../fakes_prototype.dart';

HomeViewModel _make({
  required FakeShiftService service,
  FakeHomeCoordinator? coordinator,
  FakeAuthService? auth,
  AttendanceService? attendance,
}) {
  return HomeViewModel(
    shiftService: service,
    authService: auth ?? FakeAuthService(),
    user: fakeUser,
    coordinator: coordinator ?? FakeHomeCoordinator(),
    notifications: const FakeNotificationService(),
    attendance: attendance ?? const FakeAttendanceService(),
  );
}

class _ExitSpy implements AttendanceService {
  String? action;

  @override
  Future<AttendanceData> today() async => const AttendanceData(
        date: '2026-12-01',
        entry: '08:00',
        breakTime: null,
        exit: null,
        worked: null,
        location: 'Recepção',
      );

  @override
  Future<AttendanceData> clock(String value, {String? time}) async {
    action = value;
    return const AttendanceData(
      date: '2026-12-01',
      entry: '08:00',
      breakTime: null,
      exit: '16:00',
      worked: '8h00',
      location: 'Recepção',
    );
  }
}

void main() {
  group('HomeViewModel', () {
    test('load maps shifts into presentation-ready data', () async {
      final vm = _make(service: FakeShiftService());

      await vm.load();

      expect(vm.isLoading, isFalse);
      expect(vm.errorMessage, isNull);
      expect(vm.shifts, hasLength(2));
      expect(vm.shifts.first.title, 'Recepção — Turno da manhã');
      expect(vm.shifts.first.dateLabel, '28 nov');
      expect(vm.shifts.first.timeLabel, '08:00 – 16:00');
      expect(vm.shifts.first.statusLabel, 'Confirmada');
      expect(vm.totalLabel, '2');
      expect(vm.confirmedLabel, '1');
      expect(vm.hoursLabel, '16h');
      expect(vm.greeting, 'Olá, Ana');
    });

    test('nextShift picks the earliest non-cancelled shift', () async {
      final service = FakeShiftService(
        page: ShiftPage(
          items: [
            fakeShift().copyWith(date: '2999-01-01', id: 'shift-001'),
            fakeShift(status: ShiftStatus.pending).copyWith(
              date: '2999-01-02',
              id: 'shift-002',
            ),
          ],
          page: 1,
          perPage: 20,
          total: 2,
          totalPages: 1,
        ),
      );
      final vm = _make(service: service);
      await vm.load();

      expect(vm.nextShift, isNotNull);
      expect(vm.nextShift!.id, 'shift-001');
      expect(vm.nextShiftDayLabel, '1');
      expect(vm.nextShiftDateLabel, contains(','));
      expect(vm.todayLabel, contains(' de '));
    });

    test('A5: ignora escalas ja passadas no proximo turno', () async {
      String iso(DateTime d) =>
          '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
      final now = DateTime.now();
      final service = FakeShiftService(
        page: ShiftPage(
          items: [
            fakeShift(id: 'past').copyWith(date: iso(now.subtract(const Duration(days: 1)))),
            fakeShift(id: 'future').copyWith(date: iso(now.add(const Duration(days: 1)))),
          ],
          page: 1,
          perPage: 20,
          total: 2,
          totalPages: 1,
        ),
      );
      final vm = _make(service: service);
      await vm.load();

      expect(vm.nextShift, isNotNull);
      expect(vm.nextShift!.id, 'future');
    });

    test('setFilter sends the matching domain status to the service', () async {
      final service = FakeShiftService();
      final vm = _make(service: service);

      await vm.setFilter(ds.ShiftFilter.pending);

      expect(vm.filter, ds.ShiftFilter.pending);
      expect(service.lastStatus, ShiftStatus.pending);
    });

    test('setFilter all sends a null status', () async {
      final service = FakeShiftService();
      final vm = _make(service: service);

      await vm.setFilter(ds.ShiftFilter.all);
      // No change: already "all". Switching away and back sends null again.
      await vm.setFilter(ds.ShiftFilter.confirmed);
      await vm.setFilter(ds.ShiftFilter.all);

      expect(service.lastStatus, isNull);
    });

    test('load exposes an error message when the service fails', () async {
      final vm = _make(
        service: FakeShiftService(error: ApiError('Falha na API')),
      );

      await vm.load();

      expect(vm.errorMessage, 'Falha na API');
      expect(vm.isLoading, isFalse);
      expect(vm.shifts, isEmpty);
    });

    test('openShift delegates the selected shift to the coordinator', () async {
      final coordinator = FakeHomeCoordinator();
      final vm = _make(service: FakeShiftService(), coordinator: coordinator);
      await vm.load();

      vm.openShift('shift-002');

      expect(coordinator.detailCalls, 1);
      expect(coordinator.openedShift?.status, ShiftStatus.pending);
    });

    test(
      'signOut delegates to the coordinator even when logout fails',
      () async {
        final coordinator = FakeHomeCoordinator();
        final vm = _make(
          service: FakeShiftService(),
          coordinator: coordinator,
          auth: FakeAuthService(error: ApiError('servidor fora')),
        );

        await vm.signOut();

        expect(coordinator.loginCalls, 1);
        expect(vm.isSigningOut, isFalse);
      },
    );

    test('registrar saida chama o servidor e atualiza o estado', () async {
      final spy = _ExitSpy();
      final vm = _make(service: FakeShiftService(), attendance: spy);
      await vm.load();

      expect(vm.isOnShift, isTrue);
      await vm.registerExit();

      expect(spy.action, 'exit');
      expect(vm.isOnShift, isFalse);
      expect(vm.exitMessage, contains('Saída registrada'));
    });
  });
}
