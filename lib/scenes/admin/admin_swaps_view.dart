import 'package:cuco_design_system/cuco_design_system.dart';
import 'package:flutter/material.dart';

import '../../data/services/swap_service.dart';
import 'admin_swap_status.dart';

/// Trocas do administrador: somente leitura, vindas dos detalhes já carregados.
class AdminSwapsView extends StatelessWidget {
  const AdminSwapsView({super.key, required this.swaps});

  final List<SwapData> swaps;

  @override
  Widget build(BuildContext context) {
    return KeyedSubtree(
      key: const Key('admin_swaps'),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screen,
          AppSpacing.md,
          AppSpacing.screen,
          AppSpacing.xxl,
        ),
        children: <Widget>[
          if (swaps.isEmpty)
            const StateView.empty(message: 'Sem trocas.')
          else
            for (final swap in swaps)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: SwapCard(
                  title: swap.title,
                  subtitle: swap.subtitle,
                  statusLabel: AdminSwapStatus.label(swap.status),
                  status: AdminSwapStatus.visual(swap.status),
                ),
              ),
        ],
      ),
    );
  }
}
