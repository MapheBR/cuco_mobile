import 'package:cuco_design_system/cuco_design_system.dart';
import 'package:flutter/material.dart';

import '../../shared/app_navigation_bar.dart';
import '../../shared/main_tab_coordinator.dart';
import 'swaps_view_model.dart';

/// Swap tracking scene with active/history filters and a request sheet.
class SwapsView extends StatefulWidget {
  const SwapsView({required this.viewModel, super.key});

  final SwapsViewModel viewModel;

  @override
  State<SwapsView> createState() => _SwapsViewState();
}

class _SwapsViewState extends State<SwapsView> {
  @override
  void dispose() {
    widget.viewModel.dispose();
    super.dispose();
  }

  Future<void> _requestSwap() async {
    final id = await showSwapRequestSheet(
      context: context,
      candidates: widget.viewModel.candidates,
    );
    if (!mounted) return;
    widget.viewModel.requestSwap(id);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.viewModel,
      builder: (context, _) {
        final vm = widget.viewModel;
        return AppScaffold(
          title: 'Trocas',
          bottom: AppNavigationBar(
            key: const Key('swaps_navigation'),
            selectedIndex: MainTabs.swaps,
            onDestinationSelected: vm.openTab,
          ),
          floatingActionButton: FloatingActionButton(
            key: const Key('swaps_request'),
            onPressed: _requestSwap,
            tooltip: 'Solicitar troca',
            child: const Icon(Icons.add),
          ),
          body: ListView(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
            children: [
              Wrap(
                spacing: AppSpacing.sm,
                children: [
                  FilterChip(
                    key: const Key('swaps_active'),
                    label: const Text('Ativas'),
                    selected: !vm.showHistory,
                    onSelected: (_) => vm.setHistory(false),
                  ),
                  FilterChip(
                    key: const Key('swaps_history'),
                    label: const Text('Histórico'),
                    selected: vm.showHistory,
                    onSelected: (_) => vm.setHistory(true),
                  ),
                ],
              ),
              const Gap.lg(),
              if (vm.lastRequest != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                  child: CucoToast(message: vm.lastRequest!),
                ),
              for (final item in vm.items)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: SwapCard(
                    key: Key('swap_${item.id}'),
                    title: item.title,
                    statusLabel: item.statusLabel,
                    subtitle: item.subtitle,
                    status: item.status,
                    onCancel: item.canCancel
                        ? () => vm.cancel(item.id)
                        : null,
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
