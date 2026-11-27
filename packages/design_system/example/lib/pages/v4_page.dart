import 'package:cuco_design_system/cuco_design_system.dart';
import 'package:flutter/material.dart';

/// Gallery page for the minimal identity v4 and its new components.
class V4Page extends StatelessWidget {
  const V4Page({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        Text('Identidade v4', style: Theme.of(context).textTheme.headlineMedium),
        const Gap.md(),
        const SectionHeader(title: 'Marca'),
        Container(
          height: 180,
      color: AppColors.light.primary,
      alignment: Alignment.center,
      child: const CucoLockupFloat(width: 230, isFloating: false),
    ),
        const Gap.sm(),
        const Center(child: CucoWordmark(fontSize: 32)),
        const Gap.xl(),
        const SectionHeader(title: 'Início'),
        QuickActions(
          onSwap: () {},
          onCalendar: () {},
          onAttendance: () {},
        ),
        const Gap.md(),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: const [NotificationBell(unreadCount: 3)],
        ),
        const Gap.md(),
        const SkeletonView(),
        const Gap.lg(),
        const SectionHeader(title: 'Calendário'),
        ShiftCalendar(
          year: 2026,
          month: 11,
          markers: const <int, ShiftStatus>{
            28: ShiftStatus.confirmed,
            29: ShiftStatus.pending,
          },
          selectedDay: 28,
          onDaySelected: (_) {},
        ),
        const Gap.lg(),
        const SectionHeader(title: 'Lista e acompanhamento'),
        ShiftListCard(
          shift: ShiftViewData(
            id: 'v4-1',
            title: 'Recepção',
            sector: 'Turno da manhã',
            dateLabel: '28 nov',
            timeLabel: '08:00 – 16:00',
            statusLabel: 'Confirmada',
            status: ShiftStatus.confirmed,
          ),
        ),
        const Gap.sm(),
        const SwapCard(
          title: 'Sábado 28',
          statusLabel: 'Aguardando aceite',
          subtitle: 'Para Carlos Mendes',
          status: SwapStatus.awaiting,
        ),
        const Gap.sm(),
        const CucoToast(message: 'Escala confirmada para 29/11.'),
      ],
    );
  }
}
