import 'package:cuco_design_system/cuco_design_system.dart';
import 'package:flutter/material.dart';

import '../../shared/shift_formatter.dart';
import '../../data/models/shift.dart' as domain;
import 'shift_detail_view_model.dart';

/// Shift detail screen: status, schedule and the confirm action.
class ShiftDetailView extends StatefulWidget {
  const ShiftDetailView({required this.viewModel, super.key});

  final ShiftDetailViewModel viewModel;

  @override
  State<ShiftDetailView> createState() => _ShiftDetailViewState();
}

class _ShiftDetailViewState extends State<ShiftDetailView> {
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
        final shift = vm.shift;
        final theme = Theme.of(context);
        final status = _uiStatus(shift.status);
        final hours = ShiftFormatter.hoursBetween(
          shift.startTime,
          shift.endTime,
        );

        return AppScaffold(
          title: 'Detalhe da escala',
          leading: IconButton(
            key: const Key('shift_detail_back'),
            icon: const Icon(Icons.arrow_back),
            tooltip: 'Voltar',
            onPressed: vm.back,
          ),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ShiftStatusChip(status: status, label: shift.status.label),
                      const Gap.md(),
                      Text(shift.title, style: theme.textTheme.titleLarge),
                      const Gap.sm(),
                      Text(
                        '${shift.sector} · ${ShiftFormatter.dateLabel(shift.date)}',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: context.semanticColors.muted,
                        ),
                      ),
                      const Gap.xl(),
                      _RowInfo(
                        icon: Icons.access_time,
                        label: 'Horário',
                        value: ShiftFormatter.timeRange(
                          shift.startTime,
                          shift.endTime,
                        ),
                      ),
                      _RowInfo(
                        icon: Icons.timelapse,
                        label: 'Duração',
                        value: ShiftFormatter.hours(hours),
                      ),
                      _RowInfo(
                        icon: Icons.person_outline,
                        label: 'Colaborador',
                        value: shift.collaboratorName,
                      ),
                      if (shift.notes != null) ...[
                        const Gap.md(),
                        Text('Observações', style: theme.textTheme.titleSmall),
                        const Gap.xs(),
                        Text(shift.notes!, style: theme.textTheme.bodyMedium),
                      ],
                    ],
                  ),
                ),
              ),
              if (vm.errorMessage != null) ...[
                const Gap.md(),
                Semantics(
                  liveRegion: true,
                  child: Text(
                    vm.errorMessage!,
                    key: const Key('shift_detail_error'),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: context.semanticColors.cancelled,
                    ),
                  ),
                ),
              ],
              const Gap.lg(),
              if (vm.canConfirm)
                AppButton(
                  key: const Key('shift_detail_confirm'),
                  label: 'Confirmar escala',
                  icon: Icons.check_circle_outline,
                  isLoading: vm.isLoading,
                  onPressed: vm.confirm,
                )
              else if (vm.wasConfirmed)
                Semantics(
                  label: 'Escala já confirmada',
                  child: Row(
                    children: [
                      Icon(
                        Icons.verified,
                        color: context.semanticColors.confirmed,
                      ),
                      const Gap.sm(),
                      Text(
                        'Escala confirmada',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: context.semanticColors.confirmed,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  ShiftStatus _uiStatus(domain.ShiftStatus status) => switch (status) {
        domain.ShiftStatus.confirmed => ShiftStatus.confirmed,
        domain.ShiftStatus.pending => ShiftStatus.pending,
        domain.ShiftStatus.cancelled => ShiftStatus.cancelled,
      };
}

class _RowInfo extends StatelessWidget {
  const _RowInfo({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        children: [
          Icon(icon, size: 20, color: context.semanticColors.muted),
          const Gap.md(),
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: context.semanticColors.muted,
              ),
            ),
          ),
          Text(value, style: theme.textTheme.titleSmall),
        ],
      ),
    );
  }
}
