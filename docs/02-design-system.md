# 02 — Design System

O pacote `packages/design_system/` é independente do domínio: **dinheiro, datas e status chegam já formatados como `String`**. O app consome apenas os componentes e tokens exportados pelo barrel `cuco_design_system.dart`.

## Estrutura

```
packages/design_system/
├── lib/
│   ├── cuco_design_system.dart      # barrel público
│   └── src/
│       ├── tokens/                  # cores, espaçamento, raios, tipografia, durações
│       ├── theme/                   # AppTheme + AppSemanticColors (ThemeExtension)
│       └── components/              # átomos e moléculas
├── test/                            # testes de widget
└── example/                         # Sample App (galeria interativa)
```

## Tokens

| Arquivo | Classe | Conteúdo |
|---|---|---|
| `app_colors.dart` | `AppColors` / `AppColorPalette` | Paletas clara e escura com os mesmos nomes de campos |
| `app_spacing.dart` | `AppSpacing` | Escala 4pt + `screen` |
| `app_radius.dart` | `AppRadius` | Raios e `BorderRadius` prontos |
| `app_typography.dart` | `AppTypography` | `TextTheme` completo + `tabularFigures` |
| `app_durations.dart` | `AppDurations` | `fast`, `normal`, `slow` |

## Tema

`AppTheme.light()` e `AppTheme.dark()` constroem o `ThemeData` a partir da paleta: `ColorScheme`, `TextTheme`, botões, campos, cards, snackbars, navigation bar e a extensão `AppSemanticColors`.

```dart
MaterialApp(
  theme: AppTheme.light(),
  darkTheme: AppTheme.dark(),
  home: const MinhaTela(),
)
```

`context.semanticColors` expõe as cores de domínio: `confirmed`, `pending`, `cancelled`, `warning`, `muted` (os aliases `income`/`expense`/`transfer` são mantidos por compatibilidade com os componentes legados da aula).

## Catálogo de Componentes

### Componentes base (da aula)

| Componente | Props principais | Estados |
|---|---|---|
| `AppButton` | `label`, `onPressed`, `variant`, `isLoading`, `icon`, `expanded` | primary / secondary / text, loading, desabilitado |
| `AppTextField` | `label`, `controller`, `hint`, `errorText`, `prefixIcon`, `suffix` | normal, erro, desabilitado |
| `PasswordField` | `showStrength`, `errorText`, `onChanged` | mostrar/ocultar, força da senha |
| `AppScaffold` | `body`, `title`, `actions`, `bottom`, `padded`, `showAppBar` | com/sem app bar, com/sem padding |
| `StateView` | `.loading()`, `.empty()`, `.error()` | loading, vazio, erro com retry |
| `Gap` / `EmptyDivider` | `size` / `indent` | — |
| `SectionHeader` | `title`, `actionLabel`, `onAction` | com/sem ação |
| `AppAvatar` | `name`, `imageUrl`, `size` | imagem ou iniciais |
| `MoneyText` / `CategoryBar` / `BalanceCard` / `TransactionTile` | genéricos, legados | mantidos para os testes da aula |

### Componentes novos do CUCO

| Componente | Props principais | Estados / observações |
|---|---|---|
| `CucoLogo` | `size`, `showWordmark`, `animate` | Logo vetorial desenhada com `CustomPainter`; sem dependência de imagem |
| `CucoFlyingBird` | `size`, `isFlying`, `duration` | Cuco voando com asas batendo, flutuação senoidal e linhas de velocidade |
| `ShiftStatusChip` | `status`, `compact` | confirmada (verde), pendente (laranja), cancelada (vermelho) |
| `ShiftCard` | `shift`, `onTap` | Card de escala com data, horário, setor e chip de status |
| `ShiftSummaryCard` | `total`, `confirmed`, `hours`, `monthLabel` | Resumo do dashboard com números em destaque |

### Exemplo de uso

```dart
ShiftCard(
  shift: ShiftViewData(
    title: 'Recepção — Turno da manhã',
    sector: 'Recepção',
    dateLabel: '28 nov',
    timeLabel: '08:00 – 16:00',
    statusLabel: 'Confirmada',
    status: ShiftStatus.confirmed,
  ),
  onTap: () => viewModel.openShift(id),
)
```

> Os componentes recebem **strings já formatadas** pela ViewModel. Assim o pacote não conhece `DateTime`, `intl` nem os models do app.

## Sample App

```sh
cd packages/design_system/example
flutter run
```

A galeria possui as páginas: **Tokens, Botões, Campos, Listas, Estados, Marca (logo + cuco voando) e Escalas**. Cada página mostra as variações e permite alternar tema claro/escuro.

## Testes

```sh
cd packages/design_system
flutter test
```

Cada componente possui teste de widget usando o helper `wrap()` (`MaterialApp` com `AppTheme.light()`), seguindo o padrão da aula.
