import 'package:cuco_mobile/data/models/shift.dart';
import 'package:cuco_mobile/scenes/shift_detail/shift_detail_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes.dart';

void main() {
  group('ShiftDetailViewModel', () {
    test('pending shift can be confirmed', () async {
      final service = FakeShiftService();
      final vm = ShiftDetailViewModel(
        shift: fakeShift(status: ShiftStatus.pending),
        shiftService: service,
        coordinator: FakeShiftDetailCoordinator(),
      );

      expect(vm.canConfirm, isTrue);
      await vm.confirm();

      expect(service.confirmedId, 'shift-001');
      expect(vm.shift.status, ShiftStatus.confirmed);
      expect(vm.canConfirm, isFalse);
      expect(vm.wasConfirmed, isTrue);
    });

    test('confirmed shift cannot be confirmed again', () async {
      final service = FakeShiftService();
      final vm = ShiftDetailViewModel(
        shift: fakeShift(status: ShiftStatus.confirmed),
        shiftService: service,
        coordinator: FakeShiftDetailCoordinator(),
      );

      await vm.confirm();

      expect(service.confirmedId, isNull);
      expect(vm.errorMessage, isNull);
    });

    test('shows an error when confirmation fails', () async {
      final service = FakeShiftService(error: ApiError('Escala bloqueada'));
      final vm = ShiftDetailViewModel(
        shift: fakeShift(status: ShiftStatus.pending),
        shiftService: service,
        coordinator: FakeShiftDetailCoordinator(),
      );

      await vm.confirm();

      expect(vm.errorMessage, 'Escala bloqueada');
      expect(vm.shift.status, ShiftStatus.pending);
      expect(vm.isLoading, isFalse);
    });

    test('back delegates to the coordinator', () {
      final coordinator = FakeShiftDetailCoordinator();
      final vm = ShiftDetailViewModel(
        shift: fakeShift(),
        shiftService: FakeShiftService(),
        coordinator: coordinator,
      );

      vm.back();

      expect(coordinator.calls, 1);
    });
  });
}
