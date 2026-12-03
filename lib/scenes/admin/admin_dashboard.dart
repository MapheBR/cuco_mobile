import 'package:cuco_design_system/cuco_design_system.dart' hide ShiftStatus;
import 'package:flutter/material.dart';

import '../../data/models/admin_employee.dart';
import '../../data/models/shift.dart';
import '../../shared/shift_formatter.dart';

/// Resumo operacional calculado somente a partir da lista do administrador.
class AdminDashboard extends StatelessWidget {
  const AdminDashboard({super.key, required this.employees});

  final List<AdminEmployee> employees;

  int get employeeCount => employees.length;

  int get confirmedShiftCount => employees
      .expand((employee) => employee.escalas)
      .where((shift) => shift.status == ShiftStatus.confirmed)
      .length;

  double get hoursInMonth => employees.fold<double>(
        0,
        (total, employee) => total + employee.horasNoMes,
      );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final metrics = <({String key, String title, String value})>[
      (
        key: 'dashboard_employees',
        title: 'Funcionários',
        value: '$employeeCount',
      ),
      (
        key: 'dashboard_confirmed_shifts',
        title: 'Escalas confirmadas',
        value: '$confirmedShiftCount',
      ),
      (
        key: 'dashboard_hours',
        title: 'Horas no mês',
        value: ShiftFormatter.hours(hoursInMonth),
      ),
    ];

    return Semantics(
      container: true,
      label: 'Resumo do administrador',
      child: KeyedSubtree(
        key: const Key('admin_dashboard'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const SectionHeader(title: 'Resumo'),
            Row(
              children: <Widget>[
                for (final metric in metrics) ...<Widget>[
                  Expanded(
                    child: _MetricCard(
                      cardKey: Key(metric.key),
                      title: metric.title,
                      value: metric.value,
                      valueStyle: theme.textTheme.headlineMedium?.copyWith(
                        fontFeatures: AppTypography.tabularFigures,
                      ),
                    ),
                  ),
                  if (metric != metrics.last) const Gap.sm(),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.cardKey,
    required this.title,
    required this.value,
    required this.valueStyle,
  });

  final Key cardKey;
  final String title;
  final String value;
  final TextStyle? valueStyle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = context.semanticColors.muted;
    return Semantics(
      container: true,
      label: '$title: $value',
      child: Card(
        key: cardKey,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                title,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(color: muted),
              ),
              const Gap.xs(),
              Text(value, style: valueStyle),
            ],
          ),
        ),
      ),
    );
  }
}
