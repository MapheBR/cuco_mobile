import 'package:cuco_design_system/cuco_design_system.dart';
import 'package:flutter/material.dart';

/// Barra inferior estática das abas principais.
///
/// Não usa `NavigationBar`: o indicador de seleção do Material anima e a barra
/// "pisca" toda vez que a aba muda. Aqui só a cor do índice selecionado muda —
/// a barra em si nunca é recriada nem animada; apenas o conteúdo troca.
class AppNavigationBar extends StatelessWidget {
  const AppNavigationBar({
    required this.selectedIndex,
    required this.onDestinationSelected,
    super.key,
    List<String>? labels,
    List<IconData>? icons,
  })  : _labels = labels ?? _collaboratorLabels,
        _icons = icons ?? _collaboratorIcons;

  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final List<String> _labels;
  final List<IconData> _icons;

  static const List<IconData> _collaboratorIcons = <IconData>[
    Icons.home_outlined,
    Icons.list_alt_outlined,
    Icons.swap_horiz_outlined,
    Icons.person_outline,
  ];

  static const List<String> _collaboratorLabels = <String>[
    'Início',
    'Escalas',
    'Trocas',
    'Perfil',
  ];

  @override
  Widget build(BuildContext context) {
    final palette = AppColors.light;
    return Semantics(
      container: true,
      child: Container(
        key: const Key('app_navigation'),
        height: AppSpacing.xxl * 2,
        color: palette.surface,
        child: Row(
          children: [
            for (var index = 0; index < _labels.length; index++)
              Expanded(
                child: Semantics(
                  button: true,
                  selected: index == selectedIndex,
                  label: _labels[index],
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onDestinationSelected(index),
                    child: SizedBox.expand(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            _icons[index],
                            size: AppSpacing.lg + AppSpacing.xs + AppSpacing.xxs,
                            color: index == selectedIndex
                                ? palette.primary
                                : palette.onSurfaceMuted,
                          ),
                          const SizedBox(height: AppSpacing.xxs),
                          Text(
                            _labels[index],
                            style: TextStyle(
                              fontSize: AppTypography.labelSmall.fontSize,
                              fontWeight: index == selectedIndex
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: index == selectedIndex
                                  ? palette.primary
                                  : palette.onSurfaceMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
