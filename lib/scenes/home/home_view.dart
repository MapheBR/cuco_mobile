import 'package:cuco_design_system/cuco_design_system.dart';
import 'package:flutter/material.dart';

import 'home_view_model.dart';

/// Dashboard v4: next shift, shortcuts, stat bar and a four-tab navigation.
class HomeView extends StatefulWidget {
  const HomeView({required this.viewModel, super.key});

  final HomeViewModel viewModel;

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  @override
  void initState() {
    super.initState();
    widget.viewModel.load();
  }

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
        final theme = Theme.of(context);

        return AppScaffold(
          title: 'CUCO',
          padded: false,
          actions: [
            NotificationBell(
              key: const Key('home_notifications'),
              unreadCount: vm.unreadCount,
              onTap: vm.openNotifications,
            ),
          ],
          bottom: NavigationBar(
            key: const Key('home_navigation'),
            selectedIndex: 0,
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home),
                label: 'Início',
              ),
              NavigationDestination(
                icon: Icon(Icons.list_alt_outlined),
                selectedIcon: Icon(Icons.list_alt),
                label: 'Escalas',
              ),
              NavigationDestination(
                icon: Icon(Icons.swap_horiz_outlined),
                selectedIcon: Icon(Icons.swap_horiz),
                label: 'Trocas',
              ),
              NavigationDestination(
                icon: Icon(Icons.person_outline),
                selectedIcon: Icon(Icons.person),
                label: 'Perfil',
              ),
            ],
            onDestinationSelected: (index) => switch (index) {
              1 => vm.openShifts(),
              2 => vm.openSwaps(),
              3 => vm.openProfile(),
              _ => null,
            },
          ),
          body: RefreshIndicator(
            onRefresh: vm.refresh,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screen,
                AppSpacing.lg,
                AppSpacing.screen,
                AppSpacing.xxl,
              ),
              children: [
                Text(vm.greeting, style: theme.textTheme.headlineMedium),
                const Gap.xs(),
                Text(
                  vm.todayLabel,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: context.semanticColors.muted,
                  ),
                ),
                const Gap.md(),
                if (vm.isLoading && vm.isEmpty)
                  const SkeletonView()
                else if (vm.errorMessage != null && vm.isEmpty)
                  StateView.error(
                    message: vm.errorMessage!,
                    onRetry: vm.refresh,
                  )
                else ...[
                  if (vm.nextShift != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.md),
                      child: vm.isOnShift
                          ? Card(
                              child: Padding(
                                padding: const EdgeInsets.all(AppSpacing.lg),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    Text(
                                      'Em turno',
                                      style: theme.textTheme.titleLarge,
                                    ),
                                    const Gap.md(),
                                    AppButton(
                                      label: 'Registrar saída',
                                      onPressed: vm.openAttendance,
                                    ),
                                  ],
                                ),
                              ),
                            )
                          : NextShiftHero(
                              key: const Key('home_next_shift'),
                              shift: vm.nextShift!,
                              dayLabel: vm.nextShiftDayLabel,
                              dateLabel: vm.nextShiftDateLabel,
                              onTap: () => vm.openShift(vm.nextShift!.id),
                            ),
                    ),
                  QuickActions(
                    key: const Key('home_quick_actions'),
                    onSwap: vm.openSwaps,
                    onCalendar: vm.openCalendar,
                    onAttendance: vm.openAttendance,
                  ),
                  const Gap.lg(),
                  StatStrip(
                    key: const Key('home_stat_strip'),
                    total: vm.totalLabel,
                    confirmed: vm.confirmedLabel,
                    hours: vm.hoursLabel,
                  ),
                  const Gap.lg(),
                  const SectionHeader(title: 'Próximas escalas'),
                  if (vm.shifts.isEmpty)
                    const StateView.empty(
                      message: 'Nenhuma escala encontrada para este filtro.',
                    )
                  else
                    for (final shift in vm.shifts)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                        child: ShiftTimelineTile(
                          key: Key('shift_tile_${shift.id}'),
                          shift: shift,
                          isLast: shift == vm.shifts.last,
                          onTap: () => vm.openShift(shift.id),
                        ),
                      ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
