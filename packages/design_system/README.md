# cuco_design_system

Pacote local Flutter **`cuco_design_system`** CUCO. Puro, sem dependência de domínio; strings formatadas; `ShiftViewData`; `ShiftStatus`. `package:cuco_design_system/cuco_design_system.dart`. `carteira_design_system.dart` alias legado. Sem deps externas. Flutter>=3.47.0 Dart^3.13.0. `docs/DESIGN-SYSTEM.md`, `docs/02`.

```sh
flutter analyze
flutter test
cd example && flutter pub get && flutter run -d chrome
```

## Tokens/theme
`AppColors`, `AppColorPalette`, `AppSemanticColors`, `AppSpacing`, `AppRadius`, `AppTypography`, `AppDurations`, `AppShadow`, `AppTheme.light`, `AppTheme.dark`, `AppSemanticColors`, `AppButton`, `Material3`. `AppShadow`.
Paleta `#0B1B3D`, `#FF7A00`, `#8A4306`, `#1F7A52`, `#B42E2E`, `#5B6475`, `#F4F6FA`, `#FFFFFF`, `#DCE1E8`, `#B8C1CF`. **not `#F58220`.** `context.semanticColors`. App `ThemeMode.light`.

## Componentes
`AppScaffold`, `AppButton`, `AppButton.secondary`, `AppButton.text`, `AppTextField`, `PasswordField`, `AppAvatar`, `ProfileIdentity`, `SettingsCard`, `Gap`, `SectionHeader`, `StateView`, `SkeletonView`, `CucoToast`, `AppEntrance`, `showCucoConfirmSheet`, `showCucoSignOutSheet`, `AppButtonLikeCancel`.
`CucoLogoImage`, `CucoLockup`, `CucoLockupFloat`, `CucoWordmark`, `CucoMarkImage`, `CucoSplash`, `CucoMarkPainter`. `CucoLogo`, `CucoFlyingBird` **legacy**, `CucoLogo` not official PNG. no invented.
`NextShiftHero`, `ShiftTimelineTile`, `StatStrip`, `QuickActions`, `ShiftStatusChip`, `ShiftListCard`, `ShiftSummaryCard`, `ShiftCard`, `ShiftFilterBar`, `ShiftCalendar`, `ShiftFilter`, `NotificationBell`, `NotificationTile`, `SwapCard`, `SwapStatus`, `showSwapRequestSheet`, `AttendanceClock`, `AuthBackdrop`, `AuthHeadline`. `ShiftTimelineTile no showCollaborator`. `StatStrip3`. `Money...` legacy. `AppNavigationBar` app not DS. `_Admin*` app. no `EmptyDivider`. no `ConfirmSheet`.
`AppScaffold`, `AppButton`, `AppText...`, `Password`, `Avatar`, `Profile`, `Settings`, `State`, `Cuco`, `Shift`, `Swap`, `Notification`, `Attendance`, `Stat`, `Quick`, `AppEntrance`, `show...`.

## Accessibility
`Semantics`, `AppSemanticColors`, `AppTheme`, `AppButton`, `AppAvatar`, `AppEntrance`, `CucoToast`, `reduce motion`, `AppDurations`, `SafeArea`, `target`, `tooltip`, `semanticLabel`, `not remove`.

## Sample
`example`, `docs`, no `npm`; root `CONTRIBUTING`. `docs/DESIGN-SYSTEM.md`.
