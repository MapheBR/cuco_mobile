# Design System — CUCO (`cuco_design_system`)

**Referência atual.** Pacote local `packages/design_system`, nome `cuco_design_system`, `path: packages/design_system`, **`package:cuco_design_system/cuco_design_system.dart`**. `lib/carteira_design_system.dart` é **alias legado** `export 'cuco_design_system.dart';`. Nenhum segundo Design System, sem `AppColors`/`AppTheme` duplicado no app. `docs/02-design-system.md` v4 + este doc + `packages/design_system/README.md`. `docs/05-direcao-visual.md` **legado v3**, `docs/PLANO-MUDANCA-V4.md` histórico. `docs/PADROES-PROJETO.md`. `docs/TESTE...`.

## Estrutura

```text
packages/design_system/
├── lib/cuco_design_system.dart          # barrel público
├── lib/carteira_design_system.dart      # alias legado
├── lib/src/tokens/   app_colors app_spacing app_radius app_typography app_durations app_shadows
├── lib/src/theme/    app_theme app_semantic_colors
├── lib/src/components/ ...              # 1 arquivo por componente
├── assets/brand/                        # PNG oficiais
├── test/ components + theme + test_helpers
└── example/                             # galeria
```

**Independente de domínio:** `Shift`, `AttendanceService`, `SwapService`, `MockServer`, `AdminEmployee`, `BuildContext`-em-VM não; ViewModel formata; `ShiftViewData`. `ShiftStatus` DS ≠ `ShiftStatus` domain. `AdminSwapStatus` app. `AppNavigationBar` **não** DS; app `lib/shared`. `_AdminSummaryHero`, `_AdminQuickActions`, `_AdminStatStrip`, `_AdminAction`, `_Metric...`, scene widgets app. `AdminDashboard` app. `AppScaffold` DS.

## Tokens

### `AppColors` (`app_colors.dart`, `AppColorPalette`)
Light `AppColors.light`, dark `AppColors.dark`. Campos `primary/onPrimary/primaryContainer/onPrimaryContainer`, `accent/onAccent/accentContainer/onAccentContainer`, `background/surface/surfaceVariant/onSurface/onSurfaceMuted/outline/outlineStrong`, `confirmed/pending/cancelled/warning/error/onError`; aliases `income/expense/transfer`. **Não usar `AppColors.light` em tema dark para novas telas; `Theme.of(context).colorScheme` + `context.semanticColors`.** Known `NextShiftHero`, `CucoToast`, `CucoLogo`, `AppTheme` internals, admin `_AdminSummaryHero` use `AppColors.light.primary`/`accent` (same hero language); app `AppNavigationBar` no longer `AppColors.light`; `AppNavigationBar` uses `theme` + `AppSemanticColors`.

Light `#0B1B3D`, `#FFFFFF`, `#E8EEFB`, `#0B1B3D`, `#FF7A00`, `#0B1B3D`, `#FFF1E6`, `#8A4306`, `#F4F6FA`, `#FFFFFF`, `#EEF1F6`, `#141B2E`, `#5B6475`, `#DCE1E8`, `#B8C1CF`, `#1F7A52`, `#FF7A00`, `#B42E2E`, `#8A4306`, `#B42E2E`, `#FFFFFF`.
Dark `#8FA8E6`, `#0B1B3D`, `#16264D`, `#DCE6FF`, `#FF9A3D`, `#0B1B3D`, `#4A2A0D`, `#FFD8B0`, `#0F1421`, `#171E2E`, `#222B3E`, `#EFF2F8`, `#A4AEC0`, `#37425A`, `#5A6780`, `#6DD0A2`, `#FFA451`, `#E88383`, `#FFB877`, `#E88383`, `#2A0F0B`. `primary` in `NextShiftHero` uses `AppColors.light.primary` light navy; app forces `ThemeMode.light`; `darkTheme` available for DS/gallery. `onAccent` navy.

### `AppSemanticColors` (`app_semantic_colors.dart`)
`ThemeExtension`, `AppSemanticColors.fromPalette`, `confirmed`, `pending`, `cancelled`, `warning`, `muted`, aliases `income/expense/transfer`, `copyWith`, `lerp`, `SemanticColorsContext.semanticColors`, **assert `AppTheme.light()/dark()`**. `pending` = orange not separate `pending` label color. `context.semanticColors` **colors only**, not text styles. Use `Theme.of(context).textTheme`. App `AppNavigationBar` fallback `Theme.extension<AppSemanticColors>()?.muted ?? onSurfaceVariant`, no crash; standalone `AdminEmployeeDetail` tests wrapped `AppTheme.light`.

### `AppSpacing` (`app_spacing.dart`, 4pt grid)
`xxs2`, `xs4`, `sm8`, `md12`, `lg16`, `xl24`, `xxl32`, `xxxl48`, `screen16`. No new spacing. Known `_AdminSummaryHero`, `_AdminQuickActions`, `_AdminStatStrip`, `QuickActions height68`, `NextShiftHero`, `CucoToast`, `ShiftTimelineTile`, `AppNavigationBar`, `Cuco...`, app `SizedBox` exceptions not DS tokens. `AppSpacing.xxl*2` nav. `Gap`.

### `AppRadius` (`app_radius.dart`)
`sm6`, `md10`, `lg16`, `xl28`, `pill999`; `smAll/mdAll/lgAll/xlAll/pillAll`. `CardTheme` `lgAll`, buttons `mdAll`, FAB `lgAll`, sheet `AppRadius.xl` top28, `Shift...`, `_AdminSummaryHero` `xlAll`, `InkWell`, `Divider`. `AppTheme.bottomSheetTheme` `top lg`. `showCucoConfirmSheet` `Radius.circular(28)`, `AppRadius.mdAll`. `CucoToast` `mdAll`. `AppNavigationBar`. No hardcoded radius in new DS.

### `AppTypography` (`app_typography.dart`)
Platform font, no external fonts. `TextTheme` `displayLarge 40/700 h1.1 -0.5`, `headlineMedium 26/700 h1.2`, `titleLarge22/600 h1.25`, `titleMedium16/600 h1.3`, `titleSmall14/600 h1.3`, `bodyLarge16/400 h1.45`, `bodyMedium14`, `bodySmall13 h1.4`, `labelLarge15/600 h1.2`, `labelSmall11/600 h1.2 ls0.8`, `tabularFigures` `FontFeature.tabularFigures()`. App `AppTheme` applies `AppTypography.textTheme.apply(bodyColor/displayColor)`. `AppBarTheme.titleLarge`, `labelSmall`, `bodySmall`, `bodyMedium`, `titleSmall`, `headlineMedium`. Use `Theme.of(context).textTheme`, `AppTypography` for components. **No invented 21/22/14 sizes; removed `fontSize:21` `ProfileIdentity`; admin title `headlineMedium`; `_AdminSummaryHero` uses real AppTypography; `AppNavigationBar` `labelSmall`; known exceptions `QuickActions fontSize11`, `NextShiftHero CucoWordmark fontSize13`, `CucoWordmark`, `CucoLogo`, `CucoToast`, `CucoSplash`, `AppTheme` `navigationBar fontSize12`, not new.** `AppTypography.labelSmall` not `TextStyle` solto. `docs/02` says `CucoWordmark`.

### `AppDurations`, `AppShadow`
`AppDurations.fast120`, `normal220`, `slow400`; `AppShadow.soft` navy `Color(0x1A0B1B3D) blur18 offset(0,6)`, one elevated surface. `AppTheme` `InkSparkle`, `AppEntrance`. `CucoToast` own shadow, `Cuco...`.

## `AppTheme`
`AppTheme.light()`, `AppTheme.dark()`, Material3, `ColorScheme`, `AppTypography`, `AppSemanticColors`, `scaffoldBackgroundColor`, `canvasColor`, `dividerColor`, `AppBar`, `Card`, `Input`, `FilledButton`, `OutlinedButton`, `TextButton`, `FAB`, `SnackBar`, `ListTile`, `Switch`, `Dialog`, `BottomSheet`, `NavigationBar`, `divider`. **App `CucoApp` `theme AppTheme.light`, `darkTheme AppTheme.dark`, `themeMode ThemeMode.light`.** Gallery can toggle. `context.semanticColors`. `AppScaffold`.

```dart
MaterialApp(theme: AppTheme.light(), darkTheme: AppTheme.dark(), themeMode: ThemeMode.light, home: ...);
```

`CucoApp` uses `navigatorKey`, `routes`, `initialRoute`, `debugShowCheckedModeBanner=false`. `appSession`. `docs/04`.

## Componentes DS reais

Barrel `cuco_design_system.dart`. Names verified. Not invent `Admin*`, `_Admin*`, `AppNavigationBar`, `EmptyDivider`, `ConfirmSheet`, `AdminQuickActions`, `showCollaborator`.

### Base / scaffold / feedback
`AppScaffold`, `AppButton`, `AppButtonVariant`, `AppButton.secondary`, `AppButton.text`, `AppButtonLikeCancel`, `AppTextField`, `PasswordField`, `AppAvatar`, `ProfileIdentity`, `SettingsCard`, `Gap`, `SectionHeader`, `StateView.loading`, `StateView.empty`, `StateView.error`, `SkeletonView`, `CucoToast`, `AppEntrance`, `showCucoConfirmSheet`, `showCucoSignOutSheet`. `AppScaffold(title,body,actions,leading,bottom,padded,showAppBar,floatingActionButton)`, `AppButton(label,onPressed,variant,isLoading,icon,expanded,key)`, `AppTextField(label,controller,hint,errorText,prefixIcon,suffix)`, `PasswordField`, `ProfileIdentity(name,email,roleLabel,avatarKey,avatarSize)`, `SettingsCard(reminder,swapAlert,onReminderChanged,onSwapAlertChanged)`, `StateView`, `Gap.xxs...`. **No `EmptyDivider`.** `SettingsCard` only two switches; **no LGPD/ajuda**. `showCucoConfirmSheet` cancel `Cancelar`, `danger`, `showDragHandle:false`, own handle; `showCucoSignOutSheet` `Sair da conta?`, `Sair`, `Cancelar`, message, danger.

### Marca
`CucoLogoImage`, `CucoLogo`, `CucoMarkPainter`, `CucoLockup`, `CucoLockupFloat`, `CucoWordmark`, `CucoMarkImage`, `CucoSplash`, `CucoFlyingBird`, `CucoBrandAssets`. `CucoLogoImage` PNG official. `CucoWordmark` image. `CucoMarkImage`. `CucoLockup` `CucoLogoImage` + `CucoLogoImage`... `CucoLockupFloat`. **`CucoLogo` LEGACY v3 `CustomPainter` `CucoMarkPainter`, not official PNG**, bird+clock; not new screens. `CucoSplash`. `CucoFlyingBird`. `CucoWordmark(fontSize,onDark,color)`. `CucoLogoImage(width,onDark)`. `CucoMarkImage(height,onDark)`. `CucoSplash(progress,isFloating,message)`. No invented `AuthHeadline` in barrel? `AuthBackdrop` + `AuthHeadline` read `auth_backdrop.dart`; `docs/02` lists; app login `AuthBackdrop`. Include `AuthBackdrop`, `AuthHeadline`.

### Escalas / turno
`ShiftStatusChip`, `ShiftViewData`, `ShiftStatus`, `ShiftFilter`, `ShiftFilterBar`, `ShiftListCard`, `ShiftTimelineTile`, `ShiftSummaryCard`, `ShiftCard`, `ShiftCalendar`, `NextShiftHero`, `QuickActions`, `StatStrip`. `ShiftViewData(id,title,sector,dateLabel,timeLabel,statusLabel,status,collaboratorName,notes,copyWith)`. `ShiftStatus.confirmed/pending/cancelled`. `ShiftStatusChip(status,label,compact,onDark)`. `ShiftListCard`. `ShiftTimelineTile(shift,onTap,isLast)` **no `showCollaborator`**. `ShiftCalendar`. `NextShiftHero`. `QuickActions`. `StatStrip` **3 metrics** `total/confirmed/hours`, not admin 4. Admin `_AdminStatStrip` app. `ShiftSummaryCard` legacy. `ShiftCard` legacy. `ShiftFilter`. `ShiftFilterBar`. `ShiftViewData`. `ShiftPresentation` **app not DS**. `ShiftFormatter` app.

### Notificações / trocas / ponto / nav
`NotificationBell`, `NotificationTile`, `SwapCard`, `SwapStatus`, `SwapRequestSheet`, `showSwapRequestSheet`, `AttendanceClock`. `NotificationBell(unreadCount,onTap)`, `NotificationTile(icon,title,subtitle,unread,onTap)`, `SwapCard(title,statusLabel,subtitle,status,onTap,onCancel,key)`, `SwapStatus.awaiting/approved/rejected`, `AppButtonLikeCancel`, `showSwapRequestSheet(candidates)`, `AttendanceClock(clockLabel,entryLabel,workedLabel,locationLabel,breakLabel,onPause,onExit,key)`. **Admin `SwapCard.onCancel` null read-only; collaborator `onCancel`.** `AttendanceService` app. `NotificationsView` app uses DS.

### Legado
`MoneyText`, `CategoryBar`, `BalanceCard`, `TransactionTile`, `ShiftSummaryCard`, `ShiftCard`, `CucoLogo`, `CucoFlyingBird`, `carteira_design_system`, `docs/02 legacy`, `docs/05`. Not remove; not use in new screens. `AppButtonLikeCancel` real but `SwapCard` uses. `CucoLockupFloat`. `AppShadow`. `Auth`. `Skeleton`.

## Estados + acessibilidade

`StateView.loading/message`, `StateView.empty`, `StateView.error(message,onRetry,actionLabel)`, `SkeletonView`, `AppEntrance`, `CucoToast`, `showCuco...`. `StateView` `Semantics`. Loading `Carregando...`, empty `Nenhuma...`, error `Tentar novamente`. App uses `StateView` + `StateView.error`. Admin `dashboard_loading`, `dashboard_partial`, `admin...`, `Sem escalas.`, `Sem ponto.`, `Sem trocas.`, `Nenhum funcionário.`, `Nenhuma escala...`, `Nenhuma notificação`, `Sem trocas.`, `Sem próximo turno.`, `Sem próximo turno` admin no, `Sem próximo turno.` collaborator. `AppButton` `onPressed null`, `isLoading`, `Semantics(enabled)`. `AppAvatar`. `NotificationBell`. `CucoToast.liveRegion`. `AppEntrance` reduce motion `MediaQuery.disableAnimationsOf`, `AppDurations`. `AppNavigationBar` `Semantics`. `Shift...`. `Semantics`. `tooltip`. `semanticLabel`. `find.byKey`. **No hardcoded `Semantics` removal.** `AppSemanticColors` assert. `focus` not disable. `contrast` `AppTheme` but known exceptions; don't claim universal `≥4.5` for all; `AppTheme` + tests. `AppButton` min `AppTheme` 48 + `AppButton` `Semantics`, known app `QuickActions height68`, `AppNavigationBar`, `AppButtonLikeCancel height44`, `SectionHeader TextButton`, target `≥44`. `Cuco...`. `reduce motion`.

## Como usar

```dart
import 'package:cuco_design_system/cuco_design_system.dart';

class MinhaTela extends StatelessWidget {
  const MinhaTela({super.key});
  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Perfil',
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ProfileIdentity(name: 'Ana Ribeiro', email: 'ana@cuco.com.br', roleLabel: 'Colaborador', avatarKey: const Key('profile_avatar')),
            const Gap.xl(),
            SettingsCard(reminder: true, swapAlert: true, onReminderChanged: (_) {}, onSwapAlertChanged: (_) {}),
            const Gap.lg(),
            AppButton.secondary(key: const Key('profile_sign_out'), label: 'Sair da conta', icon: Icons.logout, onPressed: () {}),
          ],
        ),
      ),
    );
  }
}
```

Shift:

```dart
ShiftTimelineTile(
  shift: ShiftPresentation.toViewData(shift), // app conversion; DS accepts ShiftViewData
  onTap: () => viewModel.openShift(shift.id),
  isLast: true,
);
```

In app code `ShiftPresentation.toViewData(shift)`, `ShiftFormatter`, `ShiftStatus`, `ShiftViewData`. No `Shift` DS. `ShiftPresentation` not DS. `_Admin...`.

## Regras novas componentes

1. Verificar se `AppButton`, `AppScaffold`, `StateView`, `SectionHeader`, `Card`, `Gap`, `Shift*`, `SwapCard`, `ProfileIdentity`, `AppAvatar`, `Notification*`, `showCuco*` já resolve.
2. Criar em `lib/src/components/<nome>.dart`, `const`, `key`, `final`, `semantic`, immutable, sem domínio/serviço/HTTP, sem `AppColors` hardcode se token, `AppSpacing`, `AppRadius`, `AppTypography`, `AppTheme`, `AppSemanticColors`, reduce motion, target, states.
3. Exportar `cuco_design_system.dart`; não `src` direto; não alias novo.
4. Teste widget `test/components/<nome>_test.dart`, `AppTheme.light`, `wrap`, light/dark `misc`, RED→GREEN, coverage. **Gallery example não obrigatório para componente app-specific; DS checklist original diz adicionar galeria+tabela; para novos DS fazer. `ProfileIdentity` adicionado DS + teste, não adicionado gallery nesta etapa.**
5. Não criar `_Admin*` DS; app.
6. Não `Slice B`.

## Galeria + testes

`packages/design_system/example`, `flutter pub get`, `flutter run`, `flutter run -d chrome`. `test_helpers.wrap`. `flutter analyze`, `flutter test`. DS test counts current 58; no `npm`. `docs/PADROES`.
