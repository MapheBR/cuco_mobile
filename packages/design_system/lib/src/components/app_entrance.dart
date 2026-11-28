import 'package:flutter/material.dart';

import '../tokens/app_durations.dart';

/// Entrada discreta: leve fade + deslocamento vertical, uma única vez.
///
/// Usada apenas em conteúdo (hero, toast, itens de lista). Nunca envolve a
/// barra de navegação — ela precisa permanecer imóvel. Com "reduzir animações"
/// ativo, o widget retorna o filho diretamente, sem qualquer movimento.
class AppEntrance extends StatelessWidget {
  const AppEntrance({required this.child, super.key, this.index = 0});

  final Widget child;

  /// Posição na sequência: 0 entra primeiro, os demais escalonam até 200 ms.
  final int index;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;

    final start = (index * 0.08).clamp(0.0, 0.2).toDouble();
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: AppDurations.slow,
      curve: Interval(start, 1, curve: Curves.easeOutCubic),
      builder: (context, value, child) => Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(0, (1 - value) * 8),
          child: child,
        ),
      ),
      child: child,
    );
  }
}
