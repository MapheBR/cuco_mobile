# 02 — Design System (identidade v4, estado real)

**Referência atual + `docs/DESIGN-SYSTEM.md`.** `packages/design_system`, `cuco_design_system`, barrel `cuco_design_system.dart`, `carteira_design_system.dart` alias legado. Pacote independente de domínio; **strings formatadas**; `ShiftViewData`; `ShiftStatus` DS; `AppSemanticColors`. `docs/05` v3 legado. `docs/DESIGN-SYSTEM.md`. no `EmptyDivider`. `CONTRIBUTING`. `AppNavigationBar` app. `_Admin*` app. `Flutter>=3.47.0`, Dart `^3.13.0`.

## Estrutura
```text
packages/design_system/
├── lib/cuco_design_system.dart
├── lib/carteira_design_system.dart
├── lib/src/tokens/ app_colors app_spacing app_radius app_typography app_durations app_shadows
├── lib/src/theme/ app_theme app_semantic_colors
├── lib/src/components/ ...
├── assets/brand/
├── test/
└── example/
```
`docs/DESIGN-SYSTEM.md` lista componentes. `cuco_design_system` exports. `AppNavigationBar` not DS. `AppScaffold`. `Cuco...`.

## Marca
Arte `packages/design_system/assets/brand`, `CucoBrandAssets`, `cuco_logo_on_dark/light`, `cuco_wordmark_on_dark/light`, `cuco_mark_on_dark/light`. `CucoLogoImage`, `CucoLockup`, `CucoLockupFloat`, `CucoWordmark`, `CucoMarkImage`, `CucoSplash`. `CucoLockup` só splash/entrada; telas internas `CucoWordmark`. `CucoLogo`/`CucoFlyingBird` **legado v3**; `CucoLogo` `CucoMarkPainter`, not PNG; not `CucoLogoImage`. `CucoWordmark`. No redesenhar. `AppBar title CUCO` app. `_AdminSummaryHero` uses `CucoWordmark`.

## Tokens
`AppColors`, `AppColorPalette`, `AppColors.light`, `AppColors.dark`, `AppSemanticColors`. `AppSpacing`, `AppRadius`, `AppTypography`, `AppDurations`, `AppShadow`. `AppTheme`.
Palette v4 light `#0B1B3D`, `#FF7A00`, `#8A4306`, `#1F7A52`, `#B42E2E`, `#5B6475`, `#F4F6FA`, `#FFFFFF`, `#DCE1E8`, `#B8C1CF`. Dark values `docs/DESIGN-SYSTEM.md`. **App `ThemeMode.light`.**
`AppSpacing 4pt`, `screen16`. `AppRadius`. `AppTypography` no external font. `AppDurations`, `AppShadow.soft`. `AppSemanticColors`. `AppTheme`.

## Componentes reais
`AppScaffold`, `AppButton`, `AppButtonVariant`, `AppButton.secondary`, `AppButton.text`, `AppTextField`, `PasswordField`, `AppAvatar`, `ProfileIdentity`, `SettingsCard`, `Gap`, `SectionHeader`, `StateView`, `SkeletonView`, `CucoToast`, `AppEntrance`, `showCucoConfirmSheet`, `showCucoSignOutSheet`, `AppButtonLikeCancel`.
`NextShiftHero`, `ShiftTimelineTile`, `StatStrip`, `QuickActions`, `CucoSplash`, `CucoLockup`, `CucoLockupFloat`, `CucoWordmark`, `CucoMarkImage`, `AuthBackdrop`, `AuthHeadline`.
`ShiftStatusChip`, `ShiftViewData`, `ShiftFilterBar`, `ShiftListCard`, `ShiftSummaryCard`, `ShiftCard`, `ShiftCalendar`, `ShiftFilter`.
`NotificationBell`, `NotificationTile`, `SwapCard`, `SwapStatus`, `SwapRequestSheet`, `showSwapRequestSheet`, `AttendanceClock`.
Legacy `MoneyText`, `CategoryBar`, `BalanceCard`, `TransactionTile`, `ShiftSummaryCard`, `ShiftCard`, `CucoLogo`, `CucoFlyingBird`. `StatStrip` 3. `_AdminStatStrip` app 4. `QuickActions` collaborator 3 `Trocar/Calendário/Ponto`, `_AdminQuickActions` app `Funcionários/Trocas/Perfil`. `SettingsCard` 2. `ShiftTimelineTile no showCollaborator`. `ConfirmSheet` no; `showCucoConfirmSheet`. `AppScaffold.padded`. `Gap`. no `EmptyDivider`. `AppButton expanded`. `AppButton.text`. `StateView`. `ProfileIdentity`. `SettingsCard`. `AppButton.secondary`. `Sair da conta`. `CucoToast not auto timer`. `showCuco...`. `showDragHandle`. `Attendance`. `Swap`. `Notification`.

### Estados
`AppButton onPressed null`, `isLoading`, `AppButtonVariant`, `StateView.loading/empty/error`, `SkeletonView`, `AppEntrance`, `CucoToast`, `showCuco...`, `NotificationBell`, `SwapCard`, `StateView.error`, `Tentar novamente`, `admin_dashboard...`, `Sem...`, `Resumo parcial.`, `_protected`. `Admin` `dashboard_partial`. no `CucoToast 4s`.

### Acessibilidade
`Semantics`, `AppSemanticColors`, `AppTheme`, `AppButton`, `AppAvatar`, `NotificationBell`, `AppEntrance`, `AppNavigationBar app`, `AppScaffold SafeArea`, `CucoToast.liveRegion`, `target≥44`, `AppTheme` min, `AppButtonLikeCancel44`, known exceptions, `MediaQuery.disableAnimationsOf`, `tooltip`, `semanticLabel`, `find.byKey`. `context.semanticColors` requires `AppTheme`. `AppNavigationBar` fallback. `docs/DESIGN-SYSTEM.md`.

## Uso real
```dart
ShiftTimelineTile(shift: ShiftPresentation.toViewData(shift), onTap: () => vm.openShift(shift.id), isLast: true);
ProfileIdentity(name: 'Ana Ribeiro', email: 'ana@cuco.com.br', roleLabel: 'Colaborador', avatarKey: const Key('profile_avatar'));
AppButton.secondary(label: 'Sair da conta', icon: Icons.logout, onPressed: onSignOut);
```
`ShiftPresentation` app. `ShiftFormatter`. `AppScaffold`. `AppTheme`. `docs/04`.

## Sample + testes
`cd packages/design_system/example`, `flutter pub get`, `flutter run`, `flutter run -d chrome`. `Tokens/Botões/Campos/Listas/Estados/Marca/Escalas/Reforma/movimento`. `cd packages/design_system`, `flutter analyze`, `flutter test`. `wrap`, `AppTheme.light`. no `npm`. `docs/PADROES`.

## Regras
`docs/DESIGN-SYSTEM.md`. no second DS. `docs/PADROES`. no invented.
