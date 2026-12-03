import 'package:cuco_design_system/cuco_design_system.dart';
import 'package:flutter/material.dart';

import '../../shared/shift_formatter.dart';
import 'admin_employees_view_model.dart';

/// Resumo operacional calculado a partir do detalhe de cada funcionario.
class AdminDashboard extends StatelessWidget {
  const AdminDashboard({
    super.key,
    required this.summary,
    this.loading = false,
    this.partial = false,
  });

  final AdminDashboardSummary summary;
  final bool loading;
  final bool partial;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final valueStyle = theme.textTheme.headlineMedium?.copyWith(
      fontFeatures: AppTypography.tabularFigures,
    );
    final metrics = <({String key, String title, String value})>[
      (key: 'dashboard_employees', title: 'Funcionários', value: '${summary.employees}'),
      (
        key: 'dashboard_confirmed_shifts',
        title: 'Escalas confirmadas',
        value: '${summary.confirmedShifts}',
      ),
      (
        key: 'dashboard_hours',
        title: 'Horas no mês',
        value: ShiftFormatter.hours(summary.hoursInMonth),
      ),
      (key: 'dashboard_trocas', title: 'Trocas', value: '${summary.swaps}'),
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
            if (loading)
              const KeyedSubtree(
                key: Key('dashboard_loading'),
                child: StateView.loading(message: 'Carregando resumo...'),
              )
            else ...<Widget>[
              if (partial)
                KeyedSubtree(
                  key: const Key('dashboard_partial'),
                  child: Semantics(
                    container: true,
                    label: 'Resumo parcial.',
                    child: Text('Resumo parcial.'),
                  ),
                ),
              Row(
                children: <Widget>[
                  for (final metric in metrics) ...<Widget>[
                    Expanded(
                      child: _MetricCard(
                        cardKey: Key(metric.key),
                        title: metric.title,
                        value: metric.value,
                        valueStyle: valueStyle,
                      ),
                    ),
                    if (metric != metrics.last) const Gap.sm(),
                  ],
                ],
              ),
            ],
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
