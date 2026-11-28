import 'package:cuco_design_system/cuco_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

/// Effective text style actually painted for [text].
TextStyle _paintedStyle(WidgetTester tester, String text) {
  final paragraph = tester.renderObject<RenderParagraph>(
    find.descendant(of: find.text(text), matching: find.byType(RichText)),
  );
  return paragraph.text.style!;
}

void main() {
  group('Textos sobre o fundo navy', () {
    // Regressão: sem um Material ancestral, o Flutter cai no
    // DefaultTextStyle.fallback() e pinta um sublinhado amarelo duplo embaixo
    // de cada palavra. Não é artefato de debug: aparece no app inteiro.
    testWidgets('CucoSplash não herda o sublinhado de fallback', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: CucoSplash(progress: 0.4, isFloating: false),
        ),
      );

      for (final label in [
        'Gestão de escalas',
        'Preparando sua próxima escala',
      ]) {
        final style = _paintedStyle(tester, label);
        expect(
          style.decoration ?? TextDecoration.none,
          TextDecoration.none,
          reason: '"$label" está sublinhado pelo DefaultTextStyle de fallback',
        );
      }
    });

    testWidgets('AuthBackdrop não herda o sublinhado de fallback', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: AuthBackdrop(child: AuthHeadline()),
        ),
      );

      final style = _paintedStyle(tester, 'Seu turno começa aqui.');
      expect(
        style.decoration ?? TextDecoration.none,
        TextDecoration.none,
        reason: 'o cabeçalho navy ficou com o sublinhado de fallback',
      );
    });
  });
}
