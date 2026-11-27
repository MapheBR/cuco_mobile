import 'package:cuco_design_system/cuco_design_system.dart';
import 'package:flutter/material.dart';

import 'home_view_model.dart';

/// Dashboard screen: renders the ViewModel state with Design System widgets.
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
            Padding(
              padding: const EdgeInsets.only(right: AppSpacing.sm),
              child: CucoLogo(size: 34, showWordmark: false),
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
          body: _body(vm, theme),
        );
      },
    );
  }

  Widget _body(HomeViewModel vm, ThemeData theme) {
    if (vm.isLoading && vm.isEmpty) return const StateView.loading();

    if (vm.errorMessage != null && vm.isEmpty) {
      return StateView.error(
        message: vm.errorMessage!,
        onRetry: vm.refresh,
      );
    }

    final shifts = vm.shifts;
    return RefreshIndicator(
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
            'Confira suas escalas de ${vm.monthLabel}',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: context.semanticColors.muted,
            ),
          ),
          const Gap.lg(),
          ShiftSummaryCard(
            total: vm.totalLabel,
            confirmed: vm.confirmedLabel,
            hours: vm.hoursLabel,
            monthLabel: vm.monthLabel,
          ),
          const Gap.lg(),
          const SectionHeader(title: 'Próximas escalas'),
          ShiftFilterBar(
            selected: vm.filter,
            onChanged: vm.setFilter,
          ),
          const Gap.md(),
          if (shifts.isEmpty)
            const StateView.empty(
              message: 'Nenhuma escala encontrada para este filtro.',
            )
          else
            for (final shift in shifts)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: ShiftCard(
                  key: Key('shift_card_${shift.id}'),
                  shift: shift,
                  onTap: () => vm.openShift(shift.id),
                ),
              ),
        ],
      ),
    );
  }
}
