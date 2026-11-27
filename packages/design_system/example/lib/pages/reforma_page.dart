import 'package:cuco_design_system/cuco_design_system.dart';
import 'package:flutter/material.dart';

const _confirmed = ShiftViewData(
  id: 'r-1',
  title: 'Recepção — Turno da manhã',
  sector: 'Recepção',
  dateLabel: '28 nov',
  timeLabel: '08:00 – 16:00',
  statusLabel: 'Confirmada',
  status: ShiftStatus.confirmed,
);

/// Gallery page for the redesign components and their states.
class ReformaPage extends StatelessWidget {
  const ReformaPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        Text('Reforma', style: Theme.of(context).textTheme.headlineMedium),
        const Gap.md(),
        NextShiftHero(
          shift: _confirmed,
          dayLabel: '28',
          dateLabel: 'quinta, novembro',
          onTap: () {},
        ),
        const Gap.xl(),
        const StatStrip(total: '6', confirmed: '3', hours: '48h'),
        const Gap.xl(),
        const SectionHeader(title: 'Timeline de escalas'),
        for (final status in ShiftStatus.values)
          ShiftTimelineTile(
            shift: ShiftViewData(
              id: 'r-${status.name}',
              title: 'Turno de ${status.name}',
              sector: 'Recepção',
              dateLabel: '28 nov',
              timeLabel: status == ShiftStatus.pending
                  ? '13:00 – 21:00'
                  : '08:00 – 16:00',
              statusLabel: status == ShiftStatus.confirmed
                  ? 'Confirmada'
                  : status == ShiftStatus.pending
                      ? 'Pendente'
                      : 'Cancelada',
              status: status,
            ),
            isLast: status == ShiftStatus.cancelled,
            onTap: () {},
          ),
        const Gap.xl(),
        const SectionHeader(title: 'Splash'),
        SizedBox(
          height: 360,
          child: CucoSplash(progress: 0.6, isFloating: false),
        ),
        const Gap.xl(),
        const SectionHeader(title: 'Backdrop de autenticação'),
        SizedBox(
          height: 420,
          child: AuthBackdrop(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: const [
                AuthHeadline(),
                Gap.lg(),
                AppTextField(label: 'E-mail'),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
