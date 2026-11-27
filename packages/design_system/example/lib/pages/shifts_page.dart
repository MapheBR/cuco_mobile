import 'package:cuco_design_system/cuco_design_system.dart';
import 'package:flutter/material.dart';

const _sampleShift = ShiftViewData(
  id: 'shift-001',
  title: 'Recepção — Turno da manhã',
  sector: 'Recepção',
  dateLabel: '28 nov',
  timeLabel: '08:00 – 16:00',
  statusLabel: 'Confirmada',
  status: ShiftStatus.confirmed,
);

/// Gallery page for the shift-specific components and their states.
class ShiftsPage extends StatelessWidget {
  const ShiftsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        Text('Escalas', style: Theme.of(context).textTheme.headlineMedium),
        const Gap.md(),
        const ShiftSummaryCard(
          total: '6',
          confirmed: '3',
          hours: '48h',
          monthLabel: 'Novembro 2026',
        ),
        const Gap.lg(),
        const SectionHeader(title: 'Status'),
        const Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            ShiftStatusChip(status: ShiftStatus.confirmed, label: 'Confirmada'),
            ShiftStatusChip(status: ShiftStatus.pending, label: 'Pendente'),
            ShiftStatusChip(status: ShiftStatus.cancelled, label: 'Cancelada'),
          ],
        ),
        const Gap.lg(),
        const SectionHeader(title: 'Cards'),
        const ShiftCard(shift: _sampleShift, onTap: null),
        const Gap.sm(),
        ShiftCard(
          shift: _sampleShift.copyWith(
            id: 'shift-002',
            title: 'Suporte — Turno da tarde',
            dateLabel: '29 nov',
            timeLabel: '13:00 – 21:00',
            statusLabel: 'Pendente',
            status: ShiftStatus.pending,
          ),
          onTap: () {},
        ),
      ],
    );
  }
}
