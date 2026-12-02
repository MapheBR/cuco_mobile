import 'package:cuco_design_system/cuco_design_system.dart';
import 'package:flutter/material.dart';

import 'shifts_view_model.dart';

/// "Minhas escalas": filter chips and cards grouped by week. Scrollable so
/// long weeks never overflow.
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
          body: vm.errorMessage != null
              ? StateView.error(message: vm.errorMessage!, onRetry: vm.load)
              : ListView(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                  children: [
                    ShiftFilterBar(
                      selected: vm.filter,
                      onChanged: vm.setFilter,
                    ),
                    SectionHeader(title: vm.weekLabel),
                    if (vm.items.isEmpty)
                      const StateView.empty(
                        message: 'Nenhuma escala encontrada para este filtro.',
                      )
                    else
                      for (final shift in vm.items)
                        Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                          child: ShiftListCard(
                            shift: shift,
                            onTap: () => vm.openShiftById(shift.id),
                          ),
                        ),
                  ],
                ),
        );
      },
    );
  }
}
