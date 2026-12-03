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
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen),
          children: <Widget>[
            const SectionHeader(title: 'Trocas'),
            if (swaps.isEmpty)
              const StateView.empty(message: 'Sem trocas.')
            else
              for (final swap in swaps)
                ListTile(
                  leading: const Icon(Icons.swap_horiz_outlined),
                  title: Text(swap.title),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(swap.subtitle),
                      Text(
                        AdminSwapStatus.label(swap.status),
                        style: TextStyle(color: AdminSwapStatus.color(context, swap.status)),
                      ),
                    ],
                  ),
                ),
          ],
        ),
      ),
    );
  }
}
