import 'package:cuco_design_system/cuco_design_system.dart';
import 'package:flutter/material.dart';

import 'calendar_view_model.dart';

/// Monthly calendar scene with markers by shift status.
class CalendarView extends StatefulWidget {
  const CalendarView({required this.viewModel, super.key});

  final CalendarViewModel viewModel;

  @override
  State<CalendarView> createState() => _CalendarViewState();
}

class _CalendarViewState extends State<CalendarView> {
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
          title: vm.monthLabel,
          leading: IconButton(
            key: const Key('calendar_previous'),
            icon: const Icon(Icons.chevron_left),
            tooltip: 'Mês anterior',
            onPressed: vm.previousMonth,
          ),
          actions: [
            IconButton(
              key: const Key('calendar_next'),
              icon: const Icon(Icons.chevron_right),
              tooltip: 'Próximo mês',
              onPressed: vm.nextMonth,
            ),
          ],
          body: vm.errorMessage != null
              ? StateView.error(message: vm.errorMessage!, onRetry: vm.load)
              : SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ShiftCalendar(
                        year: vm.month.year,
                        month: vm.month.month,
                        markers: vm.markers,
                        selectedDay: vm.selectedDay,
                        onDaySelected: vm.selectDay,
                      ),
                      const Divider(),
                      Text(
                        vm.selectedDayLabel,
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                      const Gap.sm(),
                      if (vm.selectedShift == null)
                        const StateView.empty(
                          message: 'Nenhuma escala neste dia.',
                        )
                      else
                        ShiftListCard(
                          shift: vm.selectedShift!,
                          onTap: vm.openSelectedShift,
                        ),
                    ],
                  ),
                ),
        );
      },
    );
  }
}
