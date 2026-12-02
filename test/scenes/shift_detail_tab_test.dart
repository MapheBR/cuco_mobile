import 'package:cuco_mobile/scenes/shift_detail/shift_detail_coordinator.dart';
import 'package:cuco_mobile/shared/app_navigator.dart';
import 'package:cuco_mobile/shared/main_tab_coordinator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  tearDown(() => activeTab.value = MainTabs.home);

  testWidgets('Detalhe -> Trocar seleciona aba sem empilhar rota', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: AppNavigator.key,
        home: const SizedBox(key: Key('detail_stub')),
        routes: <String, WidgetBuilder>{
          '/swaps': (_) => const SizedBox(key: Key('pushed_swaps')),
        },
      ),
    );
    await tester.pumpAndSettle();

    expect(AppNavigator.key.currentState?.canPop(), isFalse);

    const DefaultShiftDetailCoordinator().openSwap();
    await tester.pumpAndSettle();

    expect(activeTab.value, MainTabs.swaps);
    expect(AppNavigator.key.currentState?.canPop(), isFalse);
  });
}
