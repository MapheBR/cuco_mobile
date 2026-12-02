import 'package:cuco_design_system/cuco_design_system.dart';
import 'package:flutter/material.dart';

import 'attendance_view_model.dart';

/// Time-clock scene with server time and entry/exit actions.
class AttendanceView extends StatefulWidget {
  const AttendanceView({required this.viewModel, super.key});

  final AttendanceViewModel viewModel;

  @override
  State<AttendanceView> createState() => _AttendanceViewState();
}

class _AttendanceViewState extends State<AttendanceView> {
  @override
  void dispose() {
    widget.viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.viewModel,
      builder: (context, _) {
        final vm = widget.viewModel;
        return AppScaffold(
          title: 'Registro de ponto',
          leading: IconButton(
            key: const Key('attendance_back'),
            icon: const Icon(Icons.arrow_back),
            tooltip: 'Voltar',
            onPressed: vm.back,
          ),
          body: vm.errorMessage != null
              ? StateView.error(message: vm.errorMessage!, onRetry: vm.load)
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AttendanceClock(
                      key: const Key('attendance_clock'),
                      clockLabel: vm.clockLabel,
                      entryLabel: vm.entryLabel,
                      workedLabel: vm.workedLabel,
                      locationLabel: vm.locationLabel,
                      breakLabel: vm.breakLabel,
                      onPause: vm.registerPause,
                      onExit: vm.registerExit,
                    ),
                    if (vm.message != null) ...[
                      const Gap.lg(),
                      CucoToast(message: vm.message!),
                    ],
                  ],
                ),
        );
      },
    );
  }
}
