# 02 — Design System (identidade v4)

O pacote `packages/design_system/` é independente do domínio: **datas, horas e status chegam já formatados como `String`**. O app consome apenas os componentes e tokens exportados pelo barrel `cuco_design_system.dart`.

**Regra de marca:** `CucoLockup` (pássaro + nome) só na splash; nas demais telas, use `CucoWordmark` (somente "CUCO").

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
| `app_shadows.dart` | `AppShadow` | `soft` — elevação única e sutil |

Paleta v4: `primary #0B1B3D`, `accent #FF7A00` (texto navy sobre ele), `warning #8A4306`, `confirmed #1F7A52`, `cancelled #B42E2E`, `muted #5B6475`, `background #F4F6FA`, `outline #DCE1E8`, `outlineStrong #B8C1CF`.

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
| `CucoLogo` | `size`, `showWordmark`, `onDark` | Logo vetorial via `CustomPainter`; variante branca para fundos navy |
| `CucoFlyingBird` | `size`, `isFlying`, `onDark` | Cuco voando com asas batendo, flutuação e linhas de velocidade |
| `ShiftStatusChip` | `status`, `compact` | confirmada (verde), pendente (laranja), cancelada (vermelho) |
| `ShiftCard` | `shift`, `onTap` | Card de escala legado (mantido para os testes da aula) |
| `ShiftSummaryCard` | `total`, `confirmed`, `hours`, `monthLabel` | Resumo legado; a Home usa `StatStrip` |

### Componentes da reforma visual

| Componente | Props principais | Observações |
|---|---|---|
| `NextShiftHero` | `shift`, `dayLabel`, `dateLabel`, `onTap` | Única superfície elevada da Home; dia grande com numerais tabulares, sem card aninhado |
| `ShiftTimelineTile` | `shift`, `onTap`, `isLast` | Escala como linha de timeline: hora à esquerda, marcador colorido por status |
| `StatStrip` | `total`, `confirmed`, `hours` | Três métricas em linha com divisórias — sem card |
| `CucoSplash` | `progress`, `isFloating`, `message` | Logo completa flutuando + barra laranja; única tela com o lockup |
| `CucoLockup` / `CucoLockupFloat` | `width`, `onDark` / `isFloating` | Logo completa v4 (pássaro minimalista + wordmark) — só splash |
| `CucoWordmark` | `fontSize`, `onDark`, `color` | Somente "CUCO"; usado em login, app bar e hero |
| `AuthBackdrop` | `child`, `logoKey` | Palco navy do login com wordmark estático e sheet inferior |
| `AuthHeadline` | — | "Seu turno começa aqui." + apoio, em sentence case |

### Componentes v4 (novas telas)

| Componente | Props principais |
|---|---|
| `QuickActions` | `onSwap`, `onCalendar`, `onAttendance` |
| `NotificationBell` | `unreadCount`, `onTap` |
| `ShiftCalendar` | `year`, `month`, `markers`, `selectedDay`, `onDaySelected` |
| `ShiftListCard` | `shift`, `onTap` |
| `NotificationTile` | `icon`, `title`, `subtitle`, `unread`, `onTap` |
| `SwapCard` / `SwapStatus` | `title`, `statusLabel`, `subtitle`, `status`, `onCancel` |
| `SettingsCard` | switches de lembrete/troca + LGPD e ajuda |
| `AttendanceClock` | `clockLabel`, `entryLabel`, `workedLabel`, `onPause`, `onExit` |
| `SkeletonView` | esqueleto na forma do conteúdo do Início |
| `CucoToast` | `message` — toast não bloqueante |
| `showCucoConfirmSheet` | `title`, `message`, `confirmLabel`, `danger` |
| `showSwapRequestSheet` | `candidates` → id do colega escolhido |

`CucoLogo` e `CucoFlyingBird` permanecem no pacote como legados da v3 — não são usados pelas telas v4.

Tokens acrescentados: `AppShadow.soft` (sombra única e sutil) e `AppRadius.xl = 28` (raio do sheet, maior que o dos cards para manter raio concêntrico). `SectionHeader` agora usa **sentence case** — caixa alta foi removida por ser chrome genérico. A direção completa está em [`05-direcao-visual.md`](05-direcao-visual.md).

### Exemplo de uso

```dart
ShiftTimelineTile(
  shift: ShiftViewData(
    id: 'shift-001',
    title: 'Recepção — Turno da manhã',
    sector: 'Recepção',
    dateLabel: '28 nov',
    timeLabel: '08:00 – 16:00',
    statusLabel: 'Confirmada',
    status: ShiftStatus.confirmed,
  ),
  isLast: true,
  onTap: () => viewModel.openShift('shift-001'),
)
```

> Os componentes recebem **strings já formatadas** pela ViewModel. Assim o pacote não conhece `DateTime`, `intl` nem os models do app.

## Sample App

```sh
cd packages/design_system/example
flutter run
```

A galeria possui as páginas: **Tokens, Botões, Campos, Listas, Estados, Marca, Escalas e Reforma** (hero, stat strip, timeline, splash e backdrop de login). Cada página mostra as variações e permite alternar tema claro/escuro.

## Testes

```sh
cd packages/design_system
flutter test
```

Cada componente possui teste de widget usando o helper `wrap()` (`MaterialApp` com `AppTheme.light()`), seguindo o padrão da aula.
