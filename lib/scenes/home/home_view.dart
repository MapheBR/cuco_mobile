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
                    AppEntrance(
                      child: Padding(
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
                                        onPressed: vm.registerExit,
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
                    )
                  else
                    AppEntrance(
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.md),
                        child: Semantics(
                          container: true,
                          label: 'Sem próximo turno.',
                          child: Card(
                            child: Padding(
                              padding: const EdgeInsets.all(AppSpacing.lg),
                              child: Text(
                                'Sem próximo turno.',
                                style: theme.textTheme.titleLarge,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  if (vm.exitMessage != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.md),
                      child: CucoToast(
                        key: const Key('home_exit_toast'),
                        message: vm.exitMessage!,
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
                    for (var i = 0; i < vm.shifts.length; i++)
                      AppEntrance(
                        index: i,
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                          child: ShiftTimelineTile(
                            key: Key('shift_tile_${vm.shifts[i].id}'),
                            shift: vm.shifts[i],
                            isLast: i == vm.shifts.length - 1,
                            onTap: () => vm.openShift(vm.shifts[i].id),
                          ),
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
