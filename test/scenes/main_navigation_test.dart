import 'package:cuco_mobile/data/models/user.dart';
import 'package:cuco_mobile/shared/app_navigation_bar.dart';
import 'package:cuco_mobile/shared/app_session.dart';
import 'package:cuco_mobile/shared/main_shell.dart';
import 'package:cuco_mobile/shared/main_tab_coordinator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const _user = User(
  id: 'user-1',
  name: 'Ana Ribeiro',
  email: 'ana@cuco.com.br',
  role: 'collaborator',
);

Widget _shell({int initialTab = MainTabs.home}) => MaterialApp(
      home: MainShell(
        session: const AppSession(user: _user, token: 'token'),
        initialTab: initialTab,
        tabs: [
          for (var i = 0; i < MainTabs.routes.length; i++)
            SizedBox(key: Key('tab_$i')),
        ],
      ),
    );

int _visibleTab(WidgetTester tester) =>
    tester.widget<IndexedStack>(find.byType(IndexedStack)).index ?? 0;

void main() {
  testWidgets('a barra é estática: sem NavigationBar animada do Material', (
    tester,
  ) async {
    await tester.pumpWidget(_shell());

    expect(find.byType(NavigationBar), findsNothing);
    expect(find.byType(AppNavigationBar), findsOneWidget);

    final scaffold = tester.widget<Scaffold>(
      find.ancestor(
        of: find.byType(IndexedStack),
        matching: find.byType(Scaffold),
      ),
    );
    expect(scaffold.bottomNavigationBar, isA<SafeArea>());
    expect(
      find.descendant(
        of: find.byType(Scaffold),
        matching: find.byType(AppNavigationBar),
      ),
      findsOneWidget,
    );
  });

  testWidgets('trocar de aba muda só o conteúdo visível', (tester) async {
    await tester.pumpWidget(_shell());

    for (var index = 0; index < MainTabs.routes.length; index++) {
      final label = switch (index) {
        MainTabs.home => 'Início',
        MainTabs.shifts => 'Escalas',
        MainTabs.swaps => 'Trocas',
        _ => 'Perfil',
      };

      await tester.tap(find.widgetWithText(GestureDetector, label));
      await tester.pump();

      expect(_visibleTab(tester), index);
      expect(find.byType(AppNavigationBar), findsOneWidget);
      // Todas as telas continuam montadas: nada é recriado ao trocar de aba.
      for (var tab = 0; tab < MainTabs.routes.length; tab++) {
        expect(find.byKey(Key('tab_$tab'), skipOffstage: false), findsOneWidget);
      }
    }
  });

  testWidgets('tocar na aba atual não muda nada', (tester) async {
    await tester.pumpWidget(_shell(initialTab: MainTabs.swaps));
    expect(_visibleTab(tester), MainTabs.swaps);

    await tester.tap(find.widgetWithText(GestureDetector, 'Trocas'));
    await tester.pump();

    expect(_visibleTab(tester), MainTabs.swaps);
    expect(find.byType(AppNavigationBar), findsOneWidget);
  });
}
