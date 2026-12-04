import 'package:cuco_design_system/cuco_design_system.dart';
import 'package:flutter/material.dart';

import '../../data/models/admin_employee.dart';
import '../../data/models/shift.dart';
import '../../shared/shift_formatter.dart';
import 'admin_dashboard.dart';
import 'admin_employees_view_model.dart';
import 'admin_swap_status.dart';

/// Lista + detalhe do MVP admin; nenhum dado de funcionario e texto fixo.
class AdminEmployeesView extends StatefulWidget {
  const AdminEmployeesView({
    super.key,
    required this.viewModel,
    this.showDashboard = true,
    this.loadOnStart = true,
  });

  final AdminEmployeesViewModel viewModel;
  final bool showDashboard;
  final bool loadOnStart;

  @override
  State<AdminEmployeesView> createState() => _AdminEmployeesViewState();
}

class _AdminEmployeesViewState extends State<AdminEmployeesView> {
  @override
  void initState() {
    super.initState();
    if (widget.loadOnStart) widget.viewModel.load();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final vm = widget.viewModel;
        return Scaffold(
          body: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                if (widget.showDashboard &&
                    !vm.loading &&
                    vm.error == null &&
                    vm.selected == null &&
                    !vm.selectedLoading &&
                    vm.selectedError == null)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.screen,
                    ),
                    child: AdminDashboard(
                      summary: vm.dashboard,
                      loading: vm.dashboardLoading,
                      partial: vm.dashboardPartial,
                    ),
                  ),
                Expanded(child: _buildList(vm)),
                if (vm.selected != null || vm.selectedLoading || vm.selectedError != null)
                  SizedBox(height: 280, child: _buildDetail(vm)),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildList(AdminEmployeesViewModel vm) {
    if (vm.loading) return const StateView.loading(message: 'Carregando funcionários...');
    if (vm.error != null) {
      return StateView.error(message: vm.error!, onRetry: vm.retry, actionLabel: 'Tentar novamente');
    }
    if (vm.isEmpty) return const StateView.empty(message: 'Nenhum funcionário.');
    final employees = vm.selected == null
        ? vm.employees
        : vm.employees
            .where((employee) => employee.id != vm.selected!.id)
            .toList(growable: false);
    return KeyedSubtree(
      key: const Key('employee_list'),
      child: ListView.builder(
        itemCount: employees.length,
        itemBuilder: (context, index) {
          final employee = employees[index];
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Card(
                child: InkWell(
                  borderRadius: AppRadius.lgAll,
                  onTap: () => vm.selectEmployee(employee.id),
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        const Icon(Icons.person_outline),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(employee.name),
                              if (employee.cargo.isNotEmpty)
                                Text(employee.cargo),
                              Text(employee.email),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (index != employees.length - 1)
                const SizedBox(height: AppSpacing.sm),
            ],
          );
        },
      ),
    );
  }

  Widget _buildDetail(AdminEmployeesViewModel vm) {
    if (vm.selectedLoading) return const StateView.loading(message: 'Carregando funcionário...');
    if (vm.selectedError != null) {
      return StateView.error(message: vm.selectedError!, onRetry: vm.retryDetail, actionLabel: 'Tentar novamente');
    }
    final employee = vm.selected;
    if (employee == null) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            key: const Key('admin_back_to_list'),
            onPressed: vm.clearSelection,
            icon: const Icon(Icons.arrow_back),
            label: const Text('Voltar à lista'),
          ),
        ),
        Expanded(child: AdminEmployeeDetail(employee: employee)),
      ],
    );
  }
}

/// Detalhe vindo de GET /api/v1/admin/employees/{id}.
class AdminEmployeeDetail extends StatelessWidget {
  const AdminEmployeeDetail({super.key, required this.employee});

  final AdminEmployee employee;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      key: const Key('employee_detail'),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(employee.name, style: Theme.of(context).textTheme.titleMedium),
          const Text('Cargo'),
          Text(employee.cargo),
          Text(employee.email),
          const SizedBox(height: 8),
          Text('Escalas', style: Theme.of(context).textTheme.titleSmall),
          if (employee.escalas.isEmpty) const Text('Sem escalas.'),
          for (final shift in employee.escalas) _ShiftRow(shift: shift),
          Text('Horas no mês', style: Theme.of(context).textTheme.titleSmall),
          Text('${ShiftFormatter.hours(employee.horasNoMes)} no mês'),
          Text('Ponto', style: Theme.of(context).textTheme.titleSmall),
          if (employee.ponto == null)
            const Text('Sem ponto.')
          else ...<Widget>[
            Text(employee.ponto!.date),
            _PointRow(label: 'Entrada', value: employee.ponto!.entry ?? '—'),
            _PointRow(label: 'Pausa', value: employee.ponto!.breakTime ?? '—'),
            _PointRow(label: 'Saída', value: employee.ponto!.exit ?? '—'),
            _PointRow(label: 'Trabalhado', value: employee.ponto!.worked ?? '—'),
            _PointRow(label: 'Local', value: employee.ponto!.location),
          ],
          Text('Trocas', style: Theme.of(context).textTheme.titleSmall),
          if (employee.trocas.isEmpty) const Text('Sem trocas.'),
          for (final swap in employee.trocas) ...<Widget>[
            Text(swap.title),
            Text(swap.subtitle),
            Text(
              AdminSwapStatus.label(swap.status),
              style: TextStyle(color: AdminSwapStatus.color(context, swap.status)),
            ),
          ],
        ],
      ),
    );
  }
}

class _PointRow extends StatelessWidget {
  const _PointRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
      child: Row(
        children: <Widget>[
          Text(label),
          const SizedBox(width: AppSpacing.sm),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}

class _ShiftRow extends StatelessWidget {
  const _ShiftRow({required this.shift});

  final Shift shift;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(shift.title),
          Text(shift.sector),
          Text(ShiftFormatter.dateLabel(shift.date)),
          Text(ShiftFormatter.timeRange(shift.startTime, shift.endTime)),
          Text(shift.status.label),
        ],
      ),
    );
  }
}
