# Contribuindo com o CUCO

Guia prático para desenvolver o aplicativo Flutter **CUCO — Gestão de Escalas** com fidelidade ao código atual. Estado real: `README.md`, `docs/04-arquitetura-mvvm.md`, `docs/PADROES-PROJETO.md`, `docs/DESIGN-SYSTEM.md`, `docs/03-api-contracts.md`, `mock_server/README.md`, `docs/TESTE-MANUAL.md`. `docs/propostas`, `docs/01`, `docs/05`, `docs/PLANO-MUDANCA-V4`, `docs/SPRINT`, `docs/ANALISE`, `docs/WIREFRAMES`, `docs/propostas/ADMIN-MVP-CONTRATO` são **histórico**.

## Requisitos

- Flutter SDK stable **3.47.3** (CI; `pubspec` app `sdk: ^3.13.1`, DS `^3.13.0`, CI Flutter `3.47.3`, DS Flutter `>=3.47.0`).
- Node.js **>=18** para `mock_server` (`package.json`; no `npm install`, no deps).
- Chrome para web; Android/iOS/desktop targets gerados; PowerShell examples.
- `flutter pub get`.
- MockServer: `cd mock_server && npm start` ou `node server.js`; `PORT=3000`, `DELAY_MS=300`; health `http://localhost:3000/health`.
- `--dart-define=API_BASE_URL=...`; defaults `localhost`, Android `10.0.2.2`; `AppConfig`. No secrets. Demo `cuco123`, `mock-jwt-user-N` only.

## Estrutura

```text
lib/{main.dart,core,data,scenes,shared}
lib/core/{config,network,bootstrap}
lib/data/{models,services}
lib/scenes/<nome>/...
lib/scenes/admin/...
packages/design_system/{lib/src/{tokens,theme,components},assets,test,example}
mock_server/{server.js,test,package.json,README.md}
test/{core,models,scenes,services,shared,viewmodels}+fakes
integration_test/app_test.dart
docs/
```

## MVVM

View renderiza + eventos; ViewModel `ChangeNotifier`, state + validação + ações, no `BuildContext`; Model immutable `final` + `fromJson/toJson` + `copyWith` where exists; Service `ApiClient`, `ApiException`, interface; Coordinator `AppNavigator`, no business; Factory `abstract final class`, `make`, DI. `AnimatedBuilder`, `ListenableBuilder`, `notifyListeners`, `dispose`. `AppSession`, `appSession`, `SessionManager`, `_protected`, `_protectedAdmin`. `ShiftPresentation`, `ShiftFormatter`, `ShiftViewData`. No regra negócio na View. `PreferenceService` admin documented exception. `AdminArea` no `AdminFactory`. `docs/04`, `docs/PADROES`.

## Design System

Import `package:cuco_design_system/cuco_design_system.dart`. Reuse `AppScaffold`, `AppButton`, `AppButton.secondary`, `AppButton.text`, `AppTextField`, `PasswordField`, `AppAvatar`, `ProfileIdentity`, `SettingsCard`, `Gap`, `SectionHeader`, `StateView`, `SkeletonView`, `CucoToast`, `AppEntrance`, `showCucoConfirmSheet`, `showCucoSignOutSheet`, `NextShiftHero`, `ShiftTimelineTile`, `ShiftListCard`, `ShiftFilterBar`, `ShiftStatusChip`, `ShiftCalendar`, `ShiftViewData`, `ShiftStatus`, `StatStrip`, `QuickActions`, `NotificationBell`, `NotificationTile`, `SwapCard`, `showSwapRequestSheet`, `AttendanceClock`, `CucoLogoImage`, `CucoWordmark`, `AppTheme`. No second DS. `AppNavigationBar` app `lib/shared`. `_Admin*` app. `AppTheme`, `AppColors`, `AppSemanticColors`, `AppSpacing`, `AppRadius`, `AppTypography`, `AppDurations`, `AppShadow`. No invented. `docs/DESIGN-SYSTEM`, `docs/02`, `packages/design_system/README`.

New DS component: prove reuse first; `lib/src/components`, const/key/final/semantic/no domain; tokens; barrel; widget test; light/dark; gallery when DS; no `_Admin`.

## Código / estilo

Snake_case files/ids, PascalCase, camelCase, `const`, `final`, `@override`, type, `_`, no mutation/lists unmodifiable. PT-BR UI/domain. `AppSpacing`,`AppRadius`,`AppTypography`,`AppColors`,`AppSemanticColors`, no hardcoded new. `docs/PADROES`.

## Screens / states / accessibility

`scenes/<nome>`, `View`,`ViewModel`,`Coordinator`,`Factory`, `AppScaffold`, `StateView`, `Skeleton`, `CucoToast`, `AppEntrance`, `AppButton`, stable keys. `_protected`. `StateView.empty`, `Sem...`, `StateView.error`, `Tentar novamente`, `StateView.loading`, `SkeletonView`, `AppButton.isLoading`, `onPressed null`. `Semantics`, `AppSemanticColors`, `AppTheme`, target, `tooltip`, `semanticLabel`, `MediaQuery.disableAnimationsOf`, no disable focus. `notificationRevision`,`swapRevision`.

## MockServer / API

`node:http`, in-memory reset, `PORT`,`DELAY_MS`, `GET /health`, `/api/v1`, Bearer, `_publicAuthPaths`, `role`,`sessionUserId`,`userId`,`collaboratorId`, no client role/ownership. `GET/POST/PATCH/DELETE`, `PATCH`, no `PUT`, `POST /shifts`, `PATCH`, `POST confirm`, `DELETE`, `PATCH /notifications/read`, `GET/PATCH me`, `GET/POST swaps`, `DELETE`, `GET/POST attendance`, `GET admin`, admin role. No `read-all`, no `PATCH /admin`, no `Slice B`. `docs/03`, `mock_server/README`. Do not change contracts/server for docs. Seed own data not copy. `npm test` no; `node --test`. `Shell.NotFoundError` use `node server.js`.

## Tests TDD

RED → GREEN → REFACTOR. `flutter_test`, `testWidgets`, `find`, `find.byKey`, `pump`, `pumpAndSettle`, `AppTheme`, no `mockito`, fakes. Unit, ViewModel, widget, DS, Mock `node:test`, `integration_test`. no remove/hide. `docs/TESTE-MANUAL.md`, `docs/PADROES`. `test`.

```sh
flutter analyze
flutter test
cd packages/design_system && flutter analyze && flutter test
cd mock_server && node --check server.js && node --test
git diff --check
flutter test integration_test/app_test.dart -d flutter-tester --dart-define=API_BASE_URL=http://localhost:3000/api/v1
flutter test test/scenes/admin/admin_dashboard_home_test.dart
```

CI `.github/workflows/flutter.yml`. No `npm test`. No `bandit/pip-audit/npm audit` (no backend/no deps) unless separate. no push in tasks.

## Branch / commits

Branch from `main`, work PR. `main` protected, CI green. conventional `feat`,`fix`,`refactor`,`test`,`chore`,`docs`. no `git add .`, no secrets/temp, explicit stage, `git diff --cached`. no amend/rebase/reset/push unless explicitly authorized. no commit without authorization. `AGENTS`.

## Docs

Update current docs with feature. no duplicates. no invented. no `CONTRIBUTING` extra; this file. historical. `docs/03`, `docs/04`, `docs/PADROES`, `docs/DESIGN-SYSTEM.md`, `docs/TESTE-MANUAL.md`, `mock_server/README.md`, `README`.
