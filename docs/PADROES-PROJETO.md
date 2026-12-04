# Padrões do projeto — CUCO

Referência real, não idealizada. Aplica app Flutter, `packages/design_system`, `mock_server`, testes, docs. **`CONTRIBUTING.md` atual:** guia contribuição; + `AGENTS.md`. `AGENTS.md` + este doc + `README` + `docs/04` + `docs/03` + `docs/DESIGN-SYSTEM.md`. `Slice B` não. `docs/PADROES...`.

## Stack real

Flutter 3.47.3 CI / Dart `^3.13.1`, Material 3, `cuco_mobile`, pacote `cuco_design_system` local, `http`, `flutter_secure_storage`, `shared_preferences`, `cupertino_icons`, `flutter_lints`, `flutter_test`, `integration_test`. MockServer Node puro `node:http`, Node `>=18`, `node:test`, no deps. Navigator 1 `GlobalKey` `AppNavigator`, `pushNamed`, `pushReplacementNamed`, `pushNamedAndRemoveUntil`, `pop`, persistent `MainShell`/`AdminArea`, `IndexedStack`, `AppNavigationBar`, `activeTab`. **No Playwright**; integration `integration_test` `flutter-tester`. CI `.github/workflows/flutter.yml` app+DS Flutter 3.47.3; Mock tests not CI in shown file.

## MVVM

`View`, `ViewModel`, `Model`, `Service`, `Coordinator`, `Factory`. `View` no HTTP/business. `ViewModel` `ChangeNotifier`, no `BuildContext`. `Model` immutable. `Service` `ApiClient`, `ApiException`, interfaces. `Coordinator` navigation. `Factory`. `ShiftPresentation` `ShiftFormatter`. `AppSession`. `AppNavigationBar`. Admin `AdminArea`, `AdminDashboard`, `_Admin*`, `AdminEmployeesViewModel`, `AdminProfileView`; `PreferenceService` admin direct documented; `MainShell`.

### State + DI
`AnimatedBuilder`/`ListenableBuilder`, `notifyListeners`, `dispose`, `ValueNotifier`, `appSession`, `sessionNotice`, `activeTab`, `IndexedStack`. `_index`. `StatefulWidget` only real state. `setState` app views where local. `AdminArea._viewModel`. `_protected`, `_protectedAdmin`. `app_events`. No external state. `SessionManager`. `SessionStorage`. `PreferencesStorage`.

### Exceptions
Admin no `AdminFactory`. `PreferenceService` admin View. `AppNavigationBar` app. `_Admin*` app. `ShiftDetailFactory.previewShift`, `ProfileFactory.currentUser`, `UserPreview`, `DefaultServerLogin`. `AdminDashboard` pure. `AdminSwapStatus`.

## Folders

```text
lib/{main.dart,core/{config,network,bootstrap},data/{models,services},scenes/<nome>,shared}
scenes/<nome>/<nome>_view.dart
scenes/<nome>/<nome>_view_model.dart
scenes/<nome>/<nome>_coordinator.dart
scenes/<nome>/<nome>_factory.dart
scenes/admin/...
test/{core,models,scenes,services,shared,viewmodels}
integration_test/app_test.dart
packages/design_system/{lib/src/{tokens,theme,components},test,example,assets}
mock_server/{server.js,test,package.json}
docs/
```
Actual test dirs no `test/unit`, no `test/integration`, no `tests/e2e`. `test/fakes.dart`, `test/fakes_prototype.dart`. Admin scenes don't always have factory/coordinator. `scenes/admin` no `_factory`. `scenes/calendar` etc.

## Code conventions

Dart snake_case files/identifiers, PascalCase classes, camelCase members, `const`, `final`, type annotations, no `dynamic` when avoidable, `abstract interface class`, `abstract final class`, `_` private, `@override`, `const` constructors, `copyWith`, `List.unmodifiable`, `toList(growable:false)`, `whereType`, `?`, no mutation. PT-BR domain + UI; keys stable. Functions small `<50`, early return. `AppSpacing`, `AppRadius`, `AppTypography`, `AppColors`, `AppSemanticColors`; no color literal new; known legacy exceptions. Domain `ShiftStatus`, `SwapStatus`, `AppButtonVariant`, `ShiftFilter`, `ShiftViewData`, `AdminDashboardSummary`, `AdminSwapStatus`. No invented `role`. `manager` not admin.

## Reuse + tokens

Use `AppScaffold`, `AppButton`, `AppButton.secondary`, `AppButton.text`, `AppTextField`, `PasswordField`, `AppAvatar`, `ProfileIdentity`, `SettingsCard`, `StateView`, `SkeletonView`, `CucoToast`, `AppEntrance`, `Gap`, `SectionHeader`, `NextShiftHero`, `ShiftTimelineTile`, `ShiftListCard`, `ShiftFilterBar`, `ShiftStatusChip`, `ShiftCalendar`, `ShiftViewData`, `StatStrip`, `QuickActions`, `NotificationBell`, `NotificationTile`, `SwapCard`, `showSwapRequestSheet`, `AttendanceClock`, `showCucoConfirmSheet`, `showCucoSignOutSheet`, brand. `AppNavigationBar` app. `_AdminSummaryHero`, `_AdminQuickActions`, `_AdminStatStrip`, `AdminDashboard`, scene-specific `Card/InkWell`. No `EmptyDivider`. No `ConfirmSheet`. No `showCollaborator`. No `AdminFactory`. No second DS.

`AppNavigationBar` duplicates `_AdminQuickActions` style vs `QuickActions`? `_AdminQuickActions` app-private duplicate visual because labels/routes admin differ; `QuickActions` not reused due fixed `Trocar/Calendário/Ponto`. `_AdminSummaryHero` app-private dark hero because `NextShiftHero` requires `Shift`, not admin `AdminDashboardSummary`. **not DS**; `_AdminStatStrip` app because `StatStrip` has 3, admin 4. `_AdminQuickActions`. `admin_dashboard no list employees`. `ShiftTimelineTile` reused. `ProfileIdentity` DS extracted. `showCucoSignOutSheet` DS extracted. `AppNavigationBar` theme-token fix. `NotificationTile`. `AppButton.text`. `StateView`. `ShiftListCard`. `SwapCard`.

`ProfileIdentity` collaborator `Colaborador`, admin `Administrador`. `SettingsCard`. `AppButton.secondary`, `Icons.logout`, `Sair da conta`. `admin_dashboard` no `·`. `_Admin...`. `AppNavigationBar`. `ShiftViewData.collaboratorName`. no `showCollaborator`.

## States, loading, empty, errors

`isLoading/isLoading`, `errorMessage`, `_loading`, `_error`, `selectedLoading`, `selectedError`, `dashboardLoading`, `dashboardPartial`, `_unreadCount`, `notifyListeners`, `StateView`, `SkeletonView`, `AppButton.isLoading`, `onPressed null`, `CucoToast`, `CucoToast.liveRegion`, `StateView.error`, `Tentar novamente`, `StateView.empty`, `_protected`. `Sem escalas`, `Nenhuma escala`, `Sem trocas`, `Sem ponto`, `Nenhum funcionário`, `Nenhuma notificação`, `Sem próximo turno.`, admin `Sem próximo turno` no. `ApiException`, `network_error`, `invalid_json`, `_protected`, `onUnauthorized`, no stack UI, no retry `ApiClient`, `SessionBootstrap`, `StateView.error onRetry`. `AdminDashboardSummary`, `_dashboardPartial`, `Resumo parcial.`, `_loadDashboard`, `_swaps`, `_employeeDetails`.

## Accessibility

`Semantics`, `label`, `button`, `enabled`, `container`, `liveRegion`, `AppAvatar semanticLabel`, `Icon tooltip`, `AppButton`, `NotificationBell`, `StateView`, `AppEntrance`, `AppNavigationBar`, `find.byKey`, `AppSemanticColors`, `AppTheme`, `AppSpacing`, `AppRadius`, `AppTypography`, `AppColors`, `contrast`, `focus`, `target≥44`, `AppButton`, `AppTheme`, known exceptions, `reduce motion`, `MediaQuery.disableAnimationsOf`, no `disableAnimations`. `AppScaffold SafeArea`. `AppNavigationBar SafeArea` in shells. `Cuco...`. `admin`. no invented a11y tests.

## TDD + tests

Conventional task: write test first RED (`test` name `admin_..._red_test`, `*_red_test`, `profile...`, `home...`, `app_navigation...`, `admin_dashboard_home_test`, `profile_identity_test`), run RED, minimal GREEN, REFACTOR, coverage. `flutter test`, `flutter analyze`, no remove tests, no hide failures, no fake success. `Fake*`, `_Fake*`, `_No...`, `_Icons...`, `test/fakes`, `FakeAuthService`, `FakeShiftService`, `FakeProfileCoordinator`, `_FakeAdminService`, `_FakeProfileCoordinator`, `_FakeHomeCoordinator`, `_NoEmployeesAdminService`, `AppTheme.light`. `testWidgets`, `pumpWidget`, `pumpAndSettle`, `find`, `tester`, `tester.takeException`, `tester.view`, `MaterialApp`, `Scaffold`. `ShiftViewData`. `mock_server` tests real `node server.js` random `PORT` + `DELAY_MS=0`. No `mockito`.

Test types: unit (`test/models`, `test/viewmodels`, `test/services`, `test/core`, `test/shared`, `test/scenes/...` pure logic); ViewModels `test/viewmodels` + `test/scenes`; widget `test/scenes`; DS `packages/design_system/test`; Mock `node:test` `mock_server/test`; integration `integration_test`. Existing names `admin_*_red_test`, `admin_dashboard_home_test`, `app_navigation_bar_tokens_test`, `profile_identity_test`, `admin_notifications_panel_test`, `admin_employee_cards_red_test`, `admin_shell_red_test`, `admin_point_labels`, `admin_icons`, `admin_list_subtitle`, `admin_swap_status`, `admin_profile_texts`, `admin_accent`, `home_view_test`, `profile_view_test`, `shift_detail...`, `admin_mvp_red.test.js`, `swap_seed_cadastros_red.test.js`.

### Commands actual
```sh
flutter analyze
flutter test
cd packages/design_system && flutter analyze && flutter test
cd mock_server && node --test
cd mock_server && npm start
node server.js
git diff --check
flutter test integration_test/app_test.dart -d flutter-tester --dart-define=API_BASE_URL=http://localhost:3000/api/v1
flutter test test/scenes/admin/admin_dashboard_home_test.dart
flutter test test/scenes/admin
cd packages/design_system/example && flutter analyze
```
Mock has **no `npm test` script**; `node --test`, `npm start`. `npm install` not needed. `npm audit` not applicable/no dependencies; not part gate. `node --test` stable.

### Gate
`flutter analyze` no issues app+DS; `flutter test` app; DS `flutter test`; `node --test`; `git diff --check`; inspect `git status`, `git diff`, `git diff --cached`; no hidden fails; known preexisting note. `AGENTS` says 0 warnings; current task no `npm audit/bandit/pip-audit`. `CI` app+DS analyze/test. `integration` separate. `coverage` not `flutter test --coverage` gate; no 100% claim. `docs` check.

## Security + MockServer

No secrets hardcoded, no production `mock-jwt`, no `cuco123` production, no `.env` committed, no `PII/token` logs, `publicUser`, `SessionManager`, secure storage, `shared_preferences` last email only, `401`, `_publicAuthPaths`, `_protected`, `_protectedAdmin`, server `role`, `forbidden`, `not_found`, `422`, `423`, no CSP/cookies claims (`Web CSP production` aspiration in old doc not implemented), `Access-Control-Allow-Origin:*` + `OPTIONS`, no CSRF/RLS/real JWT/MockServer security, `http` local. `API_BASE_URL`, no secrets. `npm audit` no. `docs/03`.

### MockServer rules
`mock_server/server.js`, `PORT` default3000 `DELAY_MS`300, in-memory reset, no persistence, no concurrency, no `npm install`, no `package-lock`. **Do not change server contracts for docs; no new endpoints; no `read-all`; no `Slice B`; no `PATCH /admin`; no `POST` swap accept/reject; no `GET /me/preferences/{id}`; no `PUT preferences`; no `POST swap cancel`; no `POST auth/password-recovery`; no `read-all`.** Changes to mock require real `server.js`, `docs/03`, `mock_server/README`, tests; preserve `role`, `sessionUserId`, `userId`, `collaboratorId`, `publicUser`, `password` not returned, `dadosDemonstracao`, `_public...`, `_protected`, `_protectedAdmin`, `PATCH` stripping, `403`, `404`, `423`, `422`, `400`, `204`, CORS, `hoursOf`, `hoursThisMonth`, `adminSummary`, `adminEmployee`, `summary`, `requiredShiftFields`, `missingFields`, `newId`, `readJson`, `send`, `fail`, `currentUser`, `authorized`, `forbidden`, `preferencesFor`, `attendanceFor`, `notification...`, `notificationRevision`, `swapRevision`, `swapMatch`, `detailMatch`, `confirmMatch`, `_id`, `_userId`, `_collaboratorId`, `_collaboratorName`, `_role`, `_dadosDemonstracao`, `kIsWeb`, `AppConfig`. Seed only additive no copy. `docs/propostas/ADMIN...` historical.

### Seed actual
`Ana user-1`, `Gabriel user-2`, `Marcos user-3`; `cargo Colaboradora/Colaborador/Administrador`; `password cuco123`; `token mock-jwt-user-1/2/3`; `dadosDemonstracao`. Ana `shift-001..006`, notices `notice-1..3`, swaps `swap-1/2`, attendance `Recepção`, prefs. Gabriel own `shift-g01..g03`, `notice-g1/g2`, `swap-g1`, attendance `Expedição`, prefs, not copying. Admin `user-3` not collaborator/listed; admin `ponto` fallback + `preferencesByUser`, `_swaps` reads; `admin` own `userId` no shifts. `notifications` admin user3? Seed notices only user1/user2; admin `GET notifications` user3 empty unless created; no invented. `attendanceByUser` no user3 seed + fallback. `preferencesByUser` user3. `docs/03`.

## Docs
No duplicates; update current. Historical clearly. `docs/03`, `docs/04`, `docs/02`, `docs/DESIGN-SYSTEM.md`, `README`, `mock README`, `TESTE`, `AGENTS`, `docs/PADROES`. `docs/propostas/ADMIN...` historical. `docs/05` legacy. `docs/WIREFRAMES` not current. `CONTRIBUTING`. `docs/TESTE-MANUAL.md` snapshots. `docs/PADROES` `no read-all`.

## Git
Conventional commits `feat/fix/refactor/test/chore/docs`. No `git add .`, no secrets/temp/package lock unless needed. Stage explicit. `git diff --cached` before each. No amend. No revert. No push. Main protected PR CI; `origin main`. Current no push. Final checks.

## Pendências documented (not hidden)
- `_AdminQuickActions` vs `QuickActions`, `_AdminSummaryHero` vs `NextShiftHero`, `_AdminStatStrip` vs `StatStrip`, `CucoToast` hardcoded, `QuickActions`, `NextShiftHero`, `CucoLogo`, `CucoToast`, `AppTheme`, `Cuco...`, `ShiftTimelineTile` widths etc.
- `ProfilePreference` admin direct View; `PreferenceService` collaborator VM.
- `_protected` client gate + **MockServer rechecks `session.role` / ownership on every protected request**.
- `ShiftService.create/update/remove` no UI; `HttpShiftService` `status` create server but app no status; `from/to` server no app.
- admin `Colaboradores` requirement vs existing `admin_dashboard no employee names` + `ShiftTimelineTile no showCollaborator`; `ShiftViewData.collaboratorName` populated. `docs/README`.
- `Colaboradora` server `cargo` vs `Colaborador` profile.
- `AdminEmployeesView` `Flexible` + scroll; `admin_list...`.
- `_Admin...` not exported.
- `docs/TESTE-MANUAL.md` known old `flutter run -d chrome` `AppConnectionException` in harness not app.
- Preexisting infra `Shell.NotFoundError`, `AppConnectionException`, Flutter Web `_viewInsets`, N+1 `_loadDashboard`, no cancellation admin loading, no `mounted` everywhere, `CucoToast` no timer, `showDragHandle`, `docs historical`, `manager`, `fallback`, `tests counts`, `npm start`, no real security. Not silently fixed.
