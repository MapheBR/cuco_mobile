import 'package:cuco_design_system/cuco_design_system.dart';
import 'package:flutter/material.dart';

/// Gallery page for the CUCO mascot: static logo and flying animation.
class BrandPage extends StatelessWidget {
  const BrandPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        Text('Marca', style: Theme.of(context).textTheme.headlineMedium),
        const Gap.md(),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              children: [
                const CucoLogo(size: 150),
                const Gap.lg(),
                const CucoLogo(size: 110, showWordmark: false),
                const Gap.md(),
                Text(
                  'Azul-marinho #0B1B3D · Laranja #F58220',
                  style: Theme.of(context).textTheme.bodySmall,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
        const Gap.lg(),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              children: [
                const CucoFlyingBird(size: 150),
                const Gap.md(),
                const CucoFlyingBird(size: 100, isFlying: false),
                const Gap.sm(),
                Text(
                  'Acima: animado · Abaixo: em repouso',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
