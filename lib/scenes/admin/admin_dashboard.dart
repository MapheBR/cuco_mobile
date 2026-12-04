import 'package:cuco_design_system/cuco_design_system.dart';
import 'package:flutter/material.dart';

import '../../shared/shift_formatter.dart';
import 'admin_employees_view_model.dart';

/// Home administrativa na mesma linguagem da Home dos colaboradores.
class AdminDashboard extends StatelessWidget {
  const AdminDashboard({
    super.key,
    required this.summary,
    this.userName = '',
    this.loading = false,
    this.partial = false,
    this.upcomingShifts = const <ShiftViewData>[],
    this.onOpenEmployees,
    this.onOpenSwaps,
    this.onOpenProfile,
    this.onOpenShifts,
  });

  final AdminDashboardSummary summary;
  final String userName;
  final bool loading;
  final bool partial;
  final List<ShiftViewData> upcomingShifts;
  final VoidCallback? onOpenEmployees;
  final VoidCallback? onOpenSwaps;
  final VoidCallback? onOpenProfile;
  final VoidCallback? onOpenShifts;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = context.semanticColors.muted;
    final firstName =
        userName.trim().isEmpty ? '' : userName.trim().split(' ').first;
    final greeting = firstName.isEmpty ? 'Olá' : 'Olá, $firstName';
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
      (key: 'dashboard_trocas', title: 'Solicitações de troca', value: '${summary.swaps}'),
    ];

    return Semantics(
      container: true,
      label: 'Resumo do administrador',
      child: KeyedSubtree(
        key: const Key('admin_dashboard'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(greeting, style: theme.textTheme.headlineMedium),
            const Gap.xs(),
            Text(
              ShiftFormatter.fullDayLabel(DateTime.now()),
              style: theme.textTheme.bodyMedium?.copyWith(color: muted),
            ),
            const Gap.md(),
            if (loading)
              const KeyedSubtree(
                key: Key('dashboard_loading'),
                child: StateView.loading(message: 'Carregando resumo...'),
              )
            else ...<Widget>[
              AppEntrance(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                  child: _AdminSummaryHero(
                    summary: summary,
                    partial: partial,
                    onTap: onOpenEmployees,
                  ),
                ),
              ),
              _AdminQuickActions(
                key: const Key('admin_quick_actions'),
                onOpenEmployees: onOpenEmployees,
                onOpenSwaps: onOpenSwaps,
                onOpenProfile: onOpenProfile,
              ),
              const Gap.lg(),
              _AdminStatStrip(
                key: const Key('admin_stat_strip'),
                metrics: metrics,
              ),
              const Gap.lg(),
              const SectionHeader(title: 'Próximas escalas da equipe'),
              if (upcomingShifts.isEmpty)
                const StateView.empty(
                  message: 'Nenhuma escala encontrada para a equipe.',
                )
              else
                for (var i = 0; i < upcomingShifts.length; i++)
                  AppEntrance(
                    index: i,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: ShiftTimelineTile(
                        key: Key('admin_shift_tile_${upcomingShifts[i].id}'),
                        shift: upcomingShifts[i],
                        isLast: i == upcomingShifts.length - 1,
                        onTap: onOpenShifts,
                      ),
                    ),
                  ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Card escuro único, na linguagem do `NextShiftHero`, com resumo admin.
class _AdminSummaryHero extends StatelessWidget {
  const _AdminSummaryHero({
    required this.summary,
    required this.partial,
    this.onTap,
  });

  final AdminDashboardSummary summary;
  final bool partial;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: onTap != null,
      enabled: onTap != null,
      label:
          'Resumo administrativo: ${summary.employees} funcionários, '
          '${summary.confirmedShifts} escalas confirmadas, ${summary.swaps} trocas',
      child: Material(
        key: const Key('admin_summary_hero'),
        color: AppColors.light.primary,
        borderRadius: AppRadius.xlAll,
        elevation: 0,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadius.xlAll,
          child: Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              borderRadius: AppRadius.xlAll,
              boxShadow: AppShadow.soft,
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          'Resumo administrativo',
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.labelLarge.copyWith(
                            color: Colors.white.withValues(alpha: 0.85),
                          ),
                        ),
                      ),
                      const Flexible(
                        child: CucoWordmark(fontSize: 13, onDark: true),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: <Widget>[
                      Text(
                        '${summary.employees}',
                        style: AppTypography.displayLarge.copyWith(
                          color: Colors.white,
                          fontFeatures: AppTypography.tabularFigures,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                'Funcionários',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.bodyMedium.copyWith(
                                  color: Colors.white.withValues(alpha: 0.85),
                                ),
                              ),
                              Text(
                                'Equipe',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.titleMedium.copyWith(
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    '${summary.confirmedShifts} escalas confirmadas',
                    style: AppTypography.titleLarge.copyWith(
                      color: AppColors.light.accent,
                      fontFeatures: AppTypography.tabularFigures,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    '${summary.swaps} trocas, situação da equipe',
                    style: AppTypography.bodyMedium.copyWith(
                      color: Colors.white.withValues(alpha: 0.85),
                    ),
                  ),
                  if (partial)
                    KeyedSubtree(
                      key: const Key('dashboard_partial'),
                      child: Padding(
                        padding: const EdgeInsets.only(top: AppSpacing.sm),
                        child: Semantics(
                          container: true,
                          label: 'Resumo parcial.',
                          child: Text(
                            'Resumo parcial.',
                            style: AppTypography.bodyMedium.copyWith(
                              color: Colors.white.withValues(alpha: 0.85),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AdminQuickActions extends StatelessWidget {
  const _AdminQuickActions({
    super.key,
    this.onOpenEmployees,
    this.onOpenSwaps,
    this.onOpenProfile,
  });

  final VoidCallback? onOpenEmployees;
  final VoidCallback? onOpenSwaps;
  final VoidCallback? onOpenProfile;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: <Widget>[
        Expanded(
          child: _AdminAction(
            icon: Icons.list_alt_outlined,
            label: 'Funcionários',
            onTap: onOpenEmployees,
            color: theme.colorScheme.primary,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: _AdminAction(
            icon: Icons.swap_horiz,
            label: 'Trocas',
            onTap: onOpenSwaps,
            color: theme.colorScheme.primary,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: _AdminAction(
            icon: Icons.person_outline,
            label: 'Perfil',
            onTap: onOpenProfile,
            color: theme.colorScheme.secondary,
          ),
        ),
      ],
    );
  }
}

class _AdminAction extends StatelessWidget {
  const _AdminAction({
    required this.icon,
    required this.label,
    required this.onTap,
    required this.color,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.mdAll,
        child: Container(
          height: 68,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: AppRadius.mdAll,
            border: Border.all(color: Theme.of(context).colorScheme.outline),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Icon(icon, size: 20, color: color),
              const SizedBox(height: AppSpacing.xxs),
              Text(
                label,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      fontSize: 11,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AdminStatStrip extends StatelessWidget {
  const _AdminStatStrip({super.key, required this.metrics});

  final List<({String key, String title, String value})> metrics;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = context.semanticColors.muted;
    final valueStyle = theme.textTheme.headlineMedium?.copyWith(
      fontFeatures: AppTypography.tabularFigures,
    );
    return Semantics(
      container: true,
      label: 'Indicadores da equipe',
      child: Row(
        children: <Widget>[
          for (final metric in metrics) ...<Widget>[
            Expanded(
              child: Semantics(
                container: true,
                label: '${metric.title}: ${metric.value}',
                child: Column(
                  key: Key(metric.key),
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      metric.value,
                      style: valueStyle,
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      metric.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(color: muted),
                    ),
                  ],
                ),
              ),
            ),
            if (metric != metrics.last) const Gap.sm(),
          ],
        ],
      ),
    );
  }
}
