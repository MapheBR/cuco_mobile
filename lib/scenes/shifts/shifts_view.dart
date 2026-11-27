import 'package:cuco_design_system/cuco_design_system.dart';
import 'package:flutter/material.dart';

import '../../data/models/shift.dart' as domain;
import '../../shared/shift_formatter.dart';
import 'shifts_view_model.dart';

/// "Minhas escalas": filter chips and cards grouped by week.
class ShiftsView extends StatefulWidget {
  const ShiftsView({required this.viewModel, super.key});

  final ShiftsViewModel viewModel;

  @override
  State<ShiftsView> createState() => _ShiftsViewState();
}

class _ShiftsViewState extends State<ShiftsView> {
  @override
  void initState() {
    super.initState();
    widget.viewModel.load();
  }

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
          title: 'Minhas escalas',
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ShiftFilterBar(selected: vm.filter, onChanged: vm.setFilter),
              const Gap.lg(),
              const SectionHeader(title: 'Semana de 28 nov'),
              if (vm.shifts.isEmpty)
                const StateView.empty(
                  message: 'Nenhuma escala encontrada para este filtro.',
                )
              else
                for (final shift in vm.shifts)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: ShiftListCard(
                      shift: ShiftViewData(
                        id: shift.id,
                        title: shift.title,
                        sector: shift.sector,
                        dateLabel: ShiftFormatter.dateLabel(shift.date),
                        timeLabel: ShiftFormatter.timeRange(
                          shift.startTime,
                          shift.endTime,
                        ),
                        statusLabel: shift.status.label,
                        status: switch (shift.status) {
                          domain.ShiftStatus.confirmed => ShiftStatus.confirmed,
                          domain.ShiftStatus.pending => ShiftStatus.pending,
                          domain.ShiftStatus.cancelled => ShiftStatus.cancelled,
                        },
                      ),
                      onTap: () => vm.openShift(shift),
                    ),
                  ),
            ],
          ),
        );
      },
    );
  }
}
