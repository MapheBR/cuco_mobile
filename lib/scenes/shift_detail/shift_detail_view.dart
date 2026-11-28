import 'package:cuco_design_system/cuco_design_system.dart';
import 'package:flutter/material.dart';

import '../../data/models/shift.dart' as domain;
import '../../shared/shift_formatter.dart';
import 'shift_detail_view_model.dart';

/// Shift detail rebuilt as a "ticket": the day and the time rail are the
/// anchors, status is encoded in color, and no card is nested in another.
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
        final semantic = context.semanticColors;
        final statusColor = switch (shift.status) {
          domain.ShiftStatus.confirmed => semantic.confirmed,
          domain.ShiftStatus.pending => semantic.pending,
          domain.ShiftStatus.cancelled => semantic.cancelled,
        };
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
          body: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Gap.lg(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      ShiftFormatter.dateLabel(shift.date).split(' ').first,
                      style: AppTypography.displayLarge.copyWith(
                        fontFeatures: AppTypography.tabularFigures,
                      ),
                    ),
                    ShiftStatusChip(
                      status: _uiStatus(shift.status),
                      label: shift.status.label,
                    ),
                  ],
                ),
                Text(
                  ShiftFormatter.fullDayLabel(
                    ShiftFormatter.parseDate(shift.date) ?? DateTime.now(),
                  ),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: semantic.muted,
                  ),
                ),
                const Gap.lg(),
                Text(shift.title, style: theme.textTheme.headlineMedium),
                const Gap.xs(),
                Text(shift.sector, style: theme.textTheme.bodyLarge),
                const Gap.xl(),
                _TimeRail(
                  start: shift.startTime,
                  end: shift.endTime,
                  color: statusColor,
                  progress: vm.progress,
                ),
                const Gap.xl(),
                const Divider(),
                const Gap.md(),
                _InfoRow(label: 'Duração', value: ShiftFormatter.hours(hours)),
                _InfoRow(label: 'Colaborador', value: shift.collaboratorName),
                if (shift.notes != null) ...[
                  const Gap.lg(),
                  Text('Observações', style: theme.textTheme.titleSmall),
                  const Gap.xs(),
                  Text(shift.notes!, style: theme.textTheme.bodyMedium),
                ],
                if (vm.errorMessage != null) ...[
                  const Gap.md(),
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      vm.errorMessage!,
                      key: const Key('shift_detail_error'),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: semantic.cancelled,
                      ),
                    ),
                  ),
                ],
                const Gap.xl(),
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
                        Icon(Icons.verified, color: semantic.confirmed),
                        const Gap.sm(),
                        Text(
                          'Escala confirmada',
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: semantic.confirmed,
                          ),
                        ),
                      ],
                    ),
                  ),
                if (vm.successMessage != null)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.md),
                    child: CucoToast(message: vm.successMessage!),
                  ),
                const Gap.md(),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        key: const Key('shift_detail_swap'),
                        onPressed: vm.openSwap,
                        icon: const Icon(Icons.swap_horiz, size: 18),
                        label: const Text('Trocar'),
                      ),
                    ),
                    const Gap.sm(),
                    Expanded(
                      child: OutlinedButton.icon(
                        key: const Key('shift_detail_attendance'),
                        onPressed: vm.openAttendance,
                        icon: const Icon(Icons.schedule, size: 18),
                        label: const Text('Ponto'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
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

class _TimeRail extends StatelessWidget {
  const _TimeRail({
    required this.start,
    required this.end,
    required this.color,
    required this.progress,
  });

  final String start;
  final String end;
  final Color color;
  final double progress;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Das $start até $end',
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Flexible(
            child: Text(
              start,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.titleMedium.copyWith(
                fontFeatures: AppTypography.tabularFigures,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Container(
              height: 4,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.2),
                borderRadius: AppRadius.pillAll,
              ),
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: progress,
                child: Container(
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: AppRadius.pillAll,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Flexible(
            child: Text(
              end,
              textAlign: TextAlign.end,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.titleMedium.copyWith(
                fontFeatures: AppTypography.tabularFigures,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: context.semanticColors.muted,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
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
