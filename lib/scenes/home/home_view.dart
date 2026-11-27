import 'package:cuco_design_system/cuco_design_system.dart';
import 'package:flutter/material.dart';

import 'home_view_model.dart';

/// Dashboard screen: next shift first, then a quiet stat strip and a
/// scannable timeline. All data comes from the ViewModel.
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
          actions: const [
            Padding(
              padding: EdgeInsets.only(right: AppSpacing.sm),
              child: CucoLogo(size: 30, showWordmark: false),
            ),
          ],
          bottom: NavigationBar(
            key: const Key('home_navigation'),
            selectedIndex: 0,
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.schedule_outlined),
                selectedIcon: Icon(Icons.schedule),
                label: 'Escalas',
              ),
              NavigationDestination(
                icon: Icon(Icons.person_outline),
                selectedIcon: Icon(Icons.person),
                label: 'Perfil',
              ),
            ],
            onDestinationSelected: (index) {
              if (index == 1) vm.openProfile();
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
                const Gap.lg(),
                if (vm.nextShift != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.xl),
                    child: NextShiftHero(
                      key: const Key('home_next_shift'),
                      shift: vm.nextShift!,
                      dayLabel: vm.nextShiftDayLabel,
                      dateLabel: vm.nextShiftDateLabel,
                      onTap: () => vm.openShift(vm.nextShift!.id),
                    ),
                  ),
                StatStrip(
                  key: const Key('home_stat_strip'),
                  total: vm.totalLabel,
                  confirmed: vm.confirmedLabel,
                  hours: vm.hoursLabel,
                ),
                const Gap.xl(),
                const SectionHeader(title: 'Suas escalas'),
                ShiftFilterBar(selected: vm.filter, onChanged: vm.setFilter),
                const Gap.md(),
                if (vm.isLoading && vm.isEmpty)
                  const StateView.loading()
                else if (vm.errorMessage != null && vm.isEmpty)
                  StateView.error(message: vm.errorMessage!, onRetry: vm.refresh)
                else if (vm.shifts.isEmpty)
                  const StateView.empty(
                    message: 'Nenhuma escala encontrada para este filtro.',
                  )
                else
                  Column(
                    children: [
                      for (var i = 0; i < vm.shifts.length; i++)
                        ShiftTimelineTile(
                          key: Key('shift_tile_${vm.shifts[i].id}'),
                          shift: vm.shifts[i],
                          isLast: i == vm.shifts.length - 1,
                          onTap: () => vm.openShift(vm.shifts[i].id),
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
}
