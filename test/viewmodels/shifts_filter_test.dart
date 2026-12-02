import 'package:cuco_design_system/cuco_design_system.dart' as ds;
import 'package:cuco_mobile/core/network/api_exception.dart';
import 'package:cuco_mobile/scenes/shifts/shifts_coordinator.dart';
import 'package:cuco_mobile/scenes/shifts/shifts_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes.dart';

class _Coord implements ShiftsCoordinator {
  @override
  void openShiftDetail(dynamic shift) {}
}

void main() {
  test('N3: filtro reaplice localmente quando a API falha', () async {
    final service = FakeShiftService();
    final vm = ShiftsViewModel(coordinator: _Coord(), service: service);
    await vm.load();
    expect(vm.items, hasLength(2));

    service.error = const ApiException(
      statusCode: 500,
      code: 'internal_error',
      message: 'Servidor fora.',
    );
    await vm.setFilter(ds.ShiftFilter.confirmed);

    expect(vm.errorMessage, 'Servidor fora.');
    expect(vm.items, hasLength(1));
    expect(vm.items.first.status, ds.ShiftStatus.confirmed);
  });
}
