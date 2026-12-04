# Diretrizes Globais de Engenharia — CUCO

## Contexto real
Flutter 3.47.3 CI / Dart `^3.13.1`, app `cuco_mobile`, produto **CUCO — Gestão de Escalas**. **MVVM** (`View`, `ViewModel`, `Model`, `Service`, `Coordinator`, `Factory`), `ChangeNotifier`, `AppSession`, DI, `cuco_design_system` local `packages/design_system`, MockServer Node puro `mock_server/server.js`, docs `README`, `docs/04`, `docs/03`, `docs/PADROES`, `docs/DESIGN-SYSTEM.md`, `docs/02`, `docs/TESTE-MANUAL`, `AGENTS.md`. **`CONTRIBUTING.md` guia contribuição; no `Slice B`, no production backend, no `npm test` MockServer, no push unless explicitly authorized; no commits unless explicitly authorized.** `docs/propostas` historical. Android `applicationId com.example.carteira_digital` generated, not product rename. `carteira_design_system` alias.

### Perfis
Mock `Ana user-1`, `Gabriel user-2`, `Marcos admin user-3`, `cuco123`. Collaborator `_protected`, admin `_protectedAdmin role=='admin'`, server `forbidden`; admin no collaborator functions; collaborator no admin; `role=collaborator/admin`; no `manager`. `ProfileIdentity`, `AppNavigationBar`, `showCucoSignOutSheet`, `SettingsCard`, `PreferenceService`, `/auth/logout`, `PATCH /me/preferences`. `docs/05`.

### Arquitetura/Design/Mock
MVVM + DS + API docs + mock. No contract change. No invented data/components. `AppTheme`, `AppColors`, `AppSpacing`, `AppRadius`, `AppTypography`, `AppSemanticColors`, `AppScaffold`, `AppButton`, `StateView`, `AppEntrance`, `Card`, `Shift...`, `SwapCard`, `ProfileIdentity`, `SettingsCard`, `Cuco...`. `AppNavigationBar` app. no second DS. `PreferenceService`. `PATCH /notifications/read`, no `read-all`. Admin actual `/admin`. `AdminDashboard`, `AdminArea`, `AdminEmployeesViewModel`, `_loadDashboard`, `GET admin/employees`, `GET admin/employees/{id}`, no admin write, no `/admin/dashboard`. `Slice B`. no `Slice B`.

### Testes/security
`flutter analyze`, `flutter test`, DS, `node --test`, `git diff --check`, no remove tests, no hide. `flutter_secure_storage`, no secrets/PII/token logs, `publicUser`, no CSP/cookie claims. `docs`. `AGENTS`. `no CONTRIBUTING`. `no push`. `no commit without authorization`.

## Original phased guidance (adapted, no contradictions)
Fase 1 theme/prototype + DS + sample + complete API docs `docs/03`; Fase 2 MockServer + scenes + tests; Fase 3 quality + MVVM + docs. No phase skipped. Current tasks explicitly authorize commits; still no push. `main` protected PR CI; conventional. `docs`. `no commit/push` defaults.
