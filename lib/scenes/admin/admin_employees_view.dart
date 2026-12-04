import 'package:cuco_design_system/cuco_design_system.dart';
import 'package:flutter/material.dart';

import '../../data/models/admin_employee.dart';
import '../../shared/shift_formatter.dart';
import '../../shared/shift_presentation.dart';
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
        final hasDetail =
            vm.selected != null || vm.selectedLoading || vm.selectedError != null;
        if (hasDetail) {
          return SizedBox.expand(child: _buildDetail(vm));
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            if (widget.showDashboard &&
                !vm.loading &&
                vm.error == null &&
                vm.selected == null &&
                !vm.selectedLoading &&
                vm.selectedError == null)
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.screen,
                  ),
                  child: AdminDashboard(
                    summary: vm.dashboard,
                    loading: vm.dashboardLoading,
                    partial: vm.dashboardPartial,
                  ),
                ),
              ),
            Flexible(child: _buildList(vm)),
          ],
        );
      },
    );
  }

  Widget _buildList(AdminEmployeesViewModel vm) {
    if (vm.loading) {
      return const StateView.loading(message: 'Carregando funcionários...');
    }
    if (vm.error != null) {
      return StateView.error(
        message: vm.error!,
        onRetry: vm.retry,
        actionLabel: 'Tentar novamente',
      );
    }
    if (vm.isEmpty) return const StateView.empty(message: 'Nenhum funcionário.');
    final employees = vm.employees;
    return KeyedSubtree(
      key: const Key('employee_list'),
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screen,
          AppSpacing.md,
          AppSpacing.screen,
          AppSpacing.xxl,
        ),
        itemCount: employees.length,
        itemBuilder: (context, index) {
          final employee = employees[index];
          final theme = Theme.of(context);
          final muted = context.semanticColors.muted;
          return Padding(
            padding: EdgeInsets.only(
              bottom: index == employees.length - 1 ? 0 : AppSpacing.sm,
            ),
            child: Card(
              child: InkWell(
                borderRadius: AppRadius.lgAll,
                onTap: () => vm.selectEmployee(employee.id),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      AppAvatar(name: employee.name, size: AppSpacing.xl + AppSpacing.sm),
                      const Gap.sm(),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              employee.name,
                              style: theme.textTheme.titleSmall,
                            ),
                            if (employee.cargo.isNotEmpty)
                              Text(
                                employee.cargo,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: muted,
                                ),
                              ),
                            Text(
                              employee.email,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildDetail(AdminEmployeesViewModel vm) {
    final Widget body;
    if (vm.selectedLoading) {
      body = const StateView.loading(message: 'Carregando funcionário...');
    } else if (vm.selectedError != null) {
      body = StateView.error(
        message: vm.selectedError!,
        onRetry: vm.retryDetail,
        actionLabel: 'Tentar novamente',
      );
    } else if (vm.selected == null) {
      body = const SizedBox.shrink();
    } else {
      body = AdminEmployeeDetail(employee: vm.selected!);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Align(
          alignment: Alignment.centerLeft,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen),
            child: AppButton.text(
              key: const Key('admin_back_to_list'),
              label: 'Voltar à lista',
              icon: Icons.arrow_back,
              onPressed: vm.clearSelection,
            ),
          ),
        ),
        Expanded(child: body),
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
    final theme = Theme.of(context);
    final muted = context.semanticColors.muted;
    return SingleChildScrollView(
      key: const Key('employee_detail'),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screen,
        AppSpacing.sm,
        AppSpacing.screen,
        AppSpacing.xxl,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            employee.name,
            style: theme.textTheme.headlineMedium,
          ),
          const Gap.sm(),
          Text(
            'Cargo',
            style: theme.textTheme.bodySmall?.copyWith(color: muted),
          ),
          Text(employee.cargo, style: theme.textTheme.titleSmall),
          const Gap.xxs(),
          Text(
            employee.email,
            style: theme.textTheme.bodySmall?.copyWith(color: muted),
          ),
          const SectionHeader(title: 'Escalas'),
          if (employee.escalas.isEmpty)
            const StateView.empty(message: 'Sem escalas.'),
          for (final shift in employee.escalas)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: ShiftListCard(shift: ShiftPresentation.toViewData(shift)),
            ),
          const SectionHeader(title: 'Horas no mês'),
          Text('${ShiftFormatter.hours(employee.horasNoMes)} no mês'),
          const SectionHeader(title: 'Ponto'),
          if (employee.ponto == null)
            const StateView.empty(message: 'Sem ponto.')
          else ...<Widget>[
            Text(
              employee.ponto!.date,
              style: theme.textTheme.bodySmall?.copyWith(color: muted),
            ),
            _PointRow(label: 'Entrada', value: employee.ponto!.entry ?? '—'),
            _PointRow(label: 'Pausa', value: employee.ponto!.breakTime ?? '—'),
            _PointRow(label: 'Saída', value: employee.ponto!.exit ?? '—'),
            _PointRow(
              label: 'Trabalhado',
              value: employee.ponto!.worked ?? '—',
            ),
            _PointRow(label: 'Local', value: employee.ponto!.location),
          ],
          const SectionHeader(title: 'Trocas'),
          if (employee.trocas.isEmpty)
            const StateView.empty(message: 'Sem trocas.'),
          for (final swap in employee.trocas)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: SwapCard(
                title: swap.title,
                subtitle: swap.subtitle,
                statusLabel: AdminSwapStatus.label(swap.status),
                status: AdminSwapStatus.visual(swap.status),
              ),
            ),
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
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: context.semanticColors.muted,
              ),
            ),
          ),
          const Gap.sm(),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleSmall,
            ),
          ),
        ],
      ),
    );
  }
}
