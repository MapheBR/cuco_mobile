# CUCO — Gestão de Escalas

Aplicativo **Flutter 3.47.3 / Dart 3.13.x** de gestão de escalas de trabalho, com **MVVM**, **Design System** isolado, **MockServer Node puro**, autenticação Bearer e perfis **colaborador / administrador**. Não há backend produtivo, persistência externa, multi-tenancy nem `Slice B`; o servidor versionado é `mock_server/server.js`.

Aplicação real: `lib/main.dart`, `CucoApp`. Não é o template `carteira_digital`/`Carteira Digital`; o `applicationId` Android ainda se chama `com.example.carteira_digital`, mas o produto e pacote são **CUCO** / `cuco_mobile`.

## Principais funcionalidades

- **Splash** `/splash`, recuperação de sessão `SessionBootstrap` (`GET /me`; 401 limpa token; falha de rede mantém token), `AppEntrance` respeita reduzir animações.
- **Login** `/login` e-mail/senha; validação cliente; `POST /auth/login`; `SessionManager`; bloqueio MockServer 5 tentativas/60 s `423 retryAfter`; sessão persistida em `flutter_secure_storage`; `shared_preferences` só último e-mail; 401 em rota protegida limpa sessão + `Sessão expirada, faça login novamente.`; `kSessionExpiredMessage`.
- **Recuperar senha** `/forgot-password` `POST /auth/forgot-password`, resposta neutra 202, tela `LinkSentView`, reenvio 45 s; não envia e-mail real.
- **Colaborador `/main` + `/home` + `/shifts` + `/swaps` + `/profile`** `MainShell` `IndexedStack`, `AppNavigationBar`, `MainTabs` `Início/Escalas/Trocas/Perfil`, `activeTab`, estado por aba preservado; `_protected`.
  - Home `Olá, {nome}`, `ShiftFormatter.fullDayLabel`, `NextShiftHero`, `Sem próximo turno.`, `Registrar saída` só `isOnShift`, `QuickActions`, `StatStrip`, `ShiftTimelineTile`, `NotificationBell`, `SkeletonView`, `StateView`, `CucoToast`; filtros; `HomeViewModel`.
  - Escalas `ShiftsView`, `ShiftFilterBar`, `ShiftListCard`, agrupamento por semana; `ShiftService.listShifts`; fallback filtro local se API falha; status `confirmed/pending/cancelled`.
  - Calendário `/calendar` `CalendarView`, `ShiftCalendar`, `ShiftListCard`, `StateView`, `ShiftStatus`; não é aba inferior.
  - Notificações `/notifications` `NotificationsView`, `NotificationTile`, `PATCH /notifications/read`, `Marcar lidas`, `notificationRevision`, `swapRevision`, `app_events`; sino.
  - Detalhe `/shift-detail` `ShiftDetailView`, `ShiftStatusChip`, `AppButton.secondary`, confirmar pendente `POST /shifts/:id/confirm`, `ShiftService.confirm`; `Trocar`, `Ponto`; `_protected`; **não há regra de 48 h**; `ShiftDetailFactory.previewShift` só fallback offline de UI sem sessão produtiva; `_protected` bloqueia em app real.
  - Ponto `/attendance` `AttendanceView`, `AttendanceClock`, `AttendanceService`, `GET /attendance/today`, `POST /attendance/clock` `entry/break/exit`, relógio servidor, `CucoToast`.
  - Trocas `/swaps` `SwapsView`, `SwapCard`, `showSwapRequestSheet`, `SwapService`, `GET/POST /swaps`, `DELETE /swaps/:id`, `Ativas/Histórico`, cancelar só próprias `awaiting`, `SwapStatus`, `CucoToast`, `StateView`.
  - Perfil `ProfileView`, `ProfileIdentity(roleLabel:'Colaborador')`, `SettingsCard`, `PreferenceService`, `PATCH /me/preferences`, `Sair da conta`, `showCucoSignOutSheet`, `Sair`, `POST /auth/logout`, navega login mesmo se servidor falhar; `ProfileFactory` usa `session.user`; `user-1`/Ana fallback só `ProfileFactory.currentUser` não usado em produção; `Colaboradora` não é rótulo atual (cargo servidor pode ser `Colaboradora`, `ProfileView` usa `Colaborador`).
- **Administrador `/admin`** `AdminArea` + `_protectedAdmin` exige `appSession` + `user.role == 'admin'`; nome/e-mail/cliente não promovem; `_labels` `Início/Funcionários/Trocas/Perfil`; `IndexedStack`; `NotificationBell`; `NotificationsFactory.make()` abre `NotificationsView`; `AdminEmployeesViewModel`.
  - Home admin `AdminDashboard`, `AppScaffold` title `CUCO`, `Olá, {nome}` + `ShiftFormatter.fullDayLabel`, `admin_summary_hero` dark `NextShiftHero`-style, `CucoWordmark`, `_AdminSummaryHero`, `_AdminQuickActions` `Funcionários/Trocas/Perfil`, `_AdminStatStrip` `Funcionários/Escalas confirmadas/Horas no mês/Solicitações de troca`, `Próximas escalas da equipe`, `ShiftTimelineTile`, `take(3)`, `StateView`, `_viewModel.upcomingShifts`, `ShiftPresentation.toViewData`, `_select`, `onOpenEmployees/onOpenSwaps/onOpenProfile/onOpenShifts`. **Resumo calculado no app**, sem endpoint `/admin/dashboard`, sem dado inventado; `dashboard_loading`, `dashboard_partial`, `Resumo parcial.`, `Sem próximo turno` não aparece admin; `admin_dashboard` não lista funcionários; `admin_stat_strip`.
  - Funcionários `AdminEmployeesView`, `AdminEmployeeDetail`, `AdminService`, `GET /admin/employees`, `GET /admin/employees/:id`, só `role == collaborator`, admin `user-3` excluído, `_employees`, `_employeeDetails`, `_dashboard`, `_swaps`, `_dashboardPartial`, `_loadDashboard`; lista `ListView.builder`, `Card`, `InkWell`, `AppRadius.lgAll`, `AppSpacing.md`, `AppAvatar`, `Gap.sm`, `StateView`, `admin_summary...`, `employee_list`, `employee_detail`, `admin_back_to_list`, `Voltar à lista`, `Flexible`, sem `SizedBox(height:280)`, `ShiftListCard`, `ShiftPresentation`, `SwapCard`, `AdminSwapStatus`, `Ponto`, `Entrada/Pausa/Saída/Trabalhado/Local`, `Sem ponto.`, `Sem escalas.`, `Sem trocas.`, `Horas no mês`, `ShiftFormatter.hours`, `Cargo`.
  - **Não há UI admin de criar/editar/excluir escalas nem `PATCH /admin/*`; não há admin `Escalas` como aba; não há ponto admin de registrar;** `AdminEmployeeDetail` read-only; `AdminService` só list/employee.
  - Trocas admin `AdminSwapsView`, `SwapCard`, `AdminSwapStatus`, read-only, sem FAB/solicitar/cancelar, `awaiting/accepted/rejected`, `Aguardando/Aceita`, unknown `_ => status`, `SwapStatus`, `SwapCard.onCancel` null; `_viewModel.swaps`; `StateView`.
  - Notificações admin usa `NotificationService`, `NotificationSnapshot`, `NoticeData`, `admin_notifications`, `_unreadCount`, `notificationsLoader`, `unreadCountLoader`, `NotificationsFactory`, `NotificationsViewModel`, `Marcar lidas`; sem sheet `admin_notifications_panel`.
  - Perfil admin `AdminProfileView`, `ProfileIdentity(roleLabel:'Administrador')`, `AppButton.secondary`, `SettingsCard`, `PreferenceService`, `/me/preferences`, `admin_sign_out`, `Sair da conta`, `showCucoSignOutSheet`, `onSignOut`, `_coordinator.goToLogin`, token `widget.session.token`, **mesmo `showCucoSignOutSheet`**, mesma posição/estilo; `admin_profile`; sem `isLoading`.
- **Permissões**: servidor MockServer recheca `role`; `_protected` colaborador + `_protectedAdmin`; `POST/PATCH/DELETE` escalas só próprias; `DELETE /swaps` só próprias + `forbidden`; admin `forbidden` + `not_found`; nenhuma permissão nova. `cargo`/`Colaboradora`/`Colaborador`/`Administrador` ≠ `role`.

## Tecnologias

Flutter 3.47.3 CI / Dart `^3.13.1`, Material 3, `http`, `flutter_secure_storage`, `shared_preferences`, `cupertino_icons`, `flutter_lints`, `flutter_test`, `integration_test`, pacote local `cuco_design_system`, MockServer `node:http` **sem dependências externas**, `node:test`, CI `.github/workflows/flutter.yml`. Sem Playwright, `bandit`, `pip-audit`, `npm audit`, `mypy`, `ruff`, `mockito`, `provider`, `riverpod`, `bloc`, `get_it`, `intl`, `freezed`, external fonts. Português do Brasil UI. Responder docs PT-BR.

## Arquitetura MVVM

`View` (`*_view.dart`) renderiza + eventos; `ViewModel` `ChangeNotifier` estado + validação + ações; `Model` `lib/data/models` imutável `final`, `fromJson/toJson`, `copyWith` onde existe; `Service` `lib/data/services` HTTP + parse + `ApiException`, interfaces `abstract interface class`; `ApiClient` JSON/timeout 10s/Bearer/`onUnauthorized`/`ApiException`, `_publicAuthPaths`, `_request`, `dispose`, `withToken`, `network_error`, `invalid_json`, `_uri`, `_headers`; `Coordinator` navegação `AppNavigator.key`, `pushNamed`, `pushNamedAndRemoveUntil`, `pop`, `activeTab`, `notifyListeners`, `goToLogin`, `open...`, sem regra negócio; `Factory` `abstract final class`, `make`, DI; app-specific `AppSession`, `appSession`, `sessionNotice`, `SessionManager`, `SessionStorage`, `SecureSessionStorage`, `InMemorySessionStorage`, `PreferencesStorage`, `SharedPreferencesStorage`, `InMemoryPreferencesStorage`, `SessionBootstrap`; `CucoApp`.

Camadas adicionais: `lib/core`, `lib/shared`, `lib/scenes`, `lib/data`, `mock_server`, `packages/design_system`. `ShiftPresentation.toViewData` `ShiftViewData`. `ShiftFormatter`. `AdminDashboardSummary`. `AdminEmployee`. `PreferencesData`. `AuthResponse`. `User`. `NoticeData`. `NotificationSnapshot`. `SwapData`. `AttendanceData`. `ShiftPage`. `ShiftSummary`. `ShiftStatus`. `ShiftFilter`. `ShiftViewData`. `ShiftPresentation`. `AppNavigationBar`. `MainShell`. `AdminArea`. `_protected`. `_protectedAdmin`. `app_events`. `app_navigator`. `session_manager`. `shift_formatter`. `shift_presentation`. `main_tab_coordinator`.

Serviços reais: `AuthService`/`HttpAuthService`, `ShiftService`/`HttpShiftService`, `AdminService`/`HttpAdminService`, `AttendanceService`, `NotificationService`, `PasswordRecoveryService`, `PreferenceService`, `SwapService`, `SessionStorage`, `PreferencesStorage`. `ShiftService.create/update/confirm/remove`, `HttpShiftService`, `SwapService`, `PreferenceService` existem mesmo quando não há UI/botão. Nenhuma regra negócio em View.

Factories reais: `SplashFactory`, `LoginFactory`, `ServerLoginFactory`, `ForgotPasswordFactory`, `HomeFactory`, `ShiftsFactory`, `CalendarFactory`, `NotificationsFactory`, `ShiftDetailFactory`, `AttendanceFactory`, `SwapsFactory`, `ProfileFactory`. **AdminArea não tem AdminFactory**; é construído diretamente em rota `/admin`. `ProfileFactory.currentUser`; `UserPreview.fake` offline; `ShiftDetailFactory.previewShift`; `DefaultServerLogin`; `preview-token`; `mock-jwt-user-N`. Coordinators `DefaultSplashCoordinator`, `DefaultLoginCoordinator`, `DefaultForgotPasswordCoordinator`, `DefaultHomeCoordinator`, `DefaultShiftsCoordinator`, `DefaultCalendarCoordinator`, `DefaultNotificationsCoordinator`, `DefaultShiftDetailCoordinator`, `DefaultAttendanceCoordinator`, `DefaultSwapsCoordinator`, `DefaultProfileCoordinator`, `ProfileCoordinator`, `MainTabCoordinator`. Detalhes `docs/04-arquitetura-mvvm.md`.

Fluxo: usuário → View evento → ViewModel valida/`notifyListeners` → Service → `ApiClient` → MockServer → JSON → Model → ViewModel → View; erro `ApiException` → `errorMessage`/`StateView`; navegação VM→Coordinator→AppNavigator; temas `AppTheme`. Admin usa `PreferenceService` diretamente na View admin para `SettingsCard`, como perfil colaborador usa `PreferenceService` na VM `ProfileViewModel`; **exceção documentada**.

## Estrutura

```
cuco_mobile/
├── AGENTS.md
├── README.md
├── pubspec.yaml
├── analysis_options.yaml
├── lib/
│   ├── main.dart
│   ├── core/{config,network,bootstrap}
│   ├── data/{models,services}
│   ├── scenes/{splash,login,forgot_password,home,calendar,shifts,shift_detail,attendance,swaps,notifications,profile,admin}
│   └── shared/
├── test/{core,models,scenes,services,shared,viewmodels} + fakes.dart + fakes_prototype.dart
├── integration_test/app_test.dart
├── mock_server/{server.js,package.json,README.md,test}
├── packages/design_system/
│   ├── lib/cuco_design_system.dart
│   ├── lib/carteira_design_system.dart # alias legado
│   ├── lib/src/{tokens,theme,components}
│   ├── assets/brand
│   ├── test
│   └── example
├── docs/
└── .opencode/{agents,skills}
```

## Design System

`packages/design_system`, `cuco_design_system`, `package:cuco_design_system/cuco_design_system.dart`, `path: packages/design_system`. Barrel exports all public tokens/theme/components. `carteira_design_system.dart` legacy alias `export 'cuco_design_system.dart';`. No second DS. Tokens `AppColors`, `AppColorPalette`, `AppSemanticColors`, `AppSpacing`, `AppRadius`, `AppTypography`, `AppDurations`, `AppShadow`, `AppTheme`, `AppTypography.tabularFigures`. App `_AdminSummaryHero`, `_AdminQuickActions`, `_AdminStatStrip`, `AppNavigationBar`, scene-specific `Card`/`InkWell` etc are app code, not exported DS. Reuse `AppScaffold`, `AppButton`, `AppButton.secondary`, `AppButton.text`, `AppTextField`, `PasswordField`, `AppAvatar`, `ProfileIdentity`, `SettingsCard`, `Gap`, `SectionHeader`, `StateView`, `SkeletonView`, `CucoToast`, `NextShiftHero`, `ShiftTimelineTile`, `ShiftListCard`, `ShiftFilterBar`, `ShiftStatusChip`, `ShiftViewData`, `ShiftSummaryCard`, `ShiftCard`, `ShiftCalendar`, `StatStrip`, `QuickActions`, `NotificationBell`, `NotificationTile`, `SwapCard`, `SwapRequestSheet`, `showSwapRequestSheet`, `AttendanceClock`, `showCucoConfirmSheet`, `showCucoSignOutSheet`, `CucoLogoImage`, `CucoLogo`, `CucoLockup`, `CucoLockupFloat`, `CucoWordmark`, `CucoMarkImage`, `CucoMarkPainter`, `CucoSplash`, `CucoFlyingBird`, `AuthBackdrop`, `AuthHeadline`, `AppEntrance`, legacy `MoneyText/CategoryBar/BalanceCard/TransactionTile`, `AppButtonLikeCancel`. No invented components. Docs `docs/DESIGN-SYSTEM.md`, `docs/02-design-system.md`. Gallery `packages/design_system/example`.

## Pré-requisitos

- Flutter SDK stable `3.47.3` (CI), Dart `>=3.13.1`, `flutter pub get`.
- Node.js `>=18` (`mock_server/package.json`; docs antigas citam Node 22 testado, CI app não roda MockServer; no `npm install`, no dependências).
- Chrome/web-server, Android/iOS/desktop conforme targets; plataformas geradas. No push real backend. HTTP local `usesCleartextTraffic`.
- PowerShell examples no README/MockServer.

## Instalação

```sh
cd cuco_mobile
flutter pub get
cd mock_server && npm start   # não precisa npm install
cd ../packages/design_system && flutter pub get # opcional para galeria/teste isolado
```

## Configuração

`AppConfig.baseUrl`, `String.fromEnvironment('API_BASE_URL')`, `AppConfig.requestTimeout=10s`, `appName=CUCO`.
Defaults `AppConfig.baseUrlFor`: web/desktop/iOS localhost `http://localhost:3000/api/v1`; Android `http://10.0.2.2:3000/api/v1`; override `--dart-define=API_BASE_URL=...`; device físico IP LAN; `PORT`/`DELAY_MS` MockServer. **Não colocar secrets**; `mock-jwt-user-N`/`cuco123` só MockServer demo, não produção. Nenhum `.env` exigido. `MaterialApp` `AppTheme.light`, `darkTheme: AppTheme.dark()`, **`ThemeMode.light` forçado**, `debugShowCheckedModeBanner=false`. Dark existe no DS/testes, app não força `ThemeMode.system`. Push `main` protegido/PR CI verde, conventional commits `feat/fix/refactor/test/chore/docs`; **nesta tarefa sem push**; não apagar sem autorização. `Slice B` não autorizada.

## Execução

App:

```sh
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:3000/api/v1
flutter run -d <id> --dart-define=API_BASE_URL=http://10.0.2.2:3000/api/v1
flutter run -d web-server --web-port=8080 --dart-define=API_BASE_URL=http://localhost:3000/api/v1
```

MockServer: `cd mock_server && npm start` ou `node server.js`; `PORT=4000`, `DELAY_MS=0`; health `http://localhost:3000/health`; `/api/v1`. Em ambientes onde `-d chrome` falha `AppConnectionException`, usar `-d web-server` + Chrome. **Não afirmar validação pixel-perfect** sem inspeção real; `git diff --check`, testes não substituem screenshot. `Shell.NotFoundError` em `npm start` não significa MockServer down; use `node server.js`. (PowerShell `npm start --package-lock=false` só quando aplicável; não alterar lock.)

## Perfis de acesso

MockServer users in-memory: `user-1 Ana Ribeiro ana@cuco.com.br collaborator Colaboradora mock-jwt-user-1`, `user-2 Gabriel Silveira gabriel@cuco.com.br collaborator Colaborador mock-jwt-user-2`, `user-3 Marcos Moraes marcos@cuco.com.br admin Administrador mock-jwt-user-3`, senha `cuco123`. Login roteia `role=='admin'` `/admin`, else `/main`. `user-3` não colaborador/listado. **Mesma identidade visual** (`AppTheme`, `AppScaffold`, `AppNavigationBar`, `AppButton`, `Card`, `ShiftTimelineTile`, `SwapCard`, `NotificationTile`, `ProfileIdentity`, `SettingsCard`, `showCucoSignOutSheet`, `StateView`, `AppSpacing`, `AppRadius`, `AppTypography`, `AppColors`, `CucoWordmark`, `AppEntrance`, `Gap`), dados/funcionalidades diferentes; admin não ganha collaborator functions. `AppNavigationBar` admin labels `Início/Funcionários/Trocas/Perfil`; collaborator `Início/Escalas/Trocas/Perfil`. `showCollaborator` **não existe**; `ShiftViewData.collaboratorName` populado mas `ShiftTimelineTile` não mostra nome; `admin_dashboard` não lista funcionários; conflito com pedido de colaboradores resolvido preservando teste/regra existente. `admin_dashboard` `_AdminStatStrip` tem **4** métricas; `StatStrip` DS tem 3. `Funcionários` admin (funcionários), `Escalas` collaborator. `AdminArea` não usa `_protected` para admin; `_protectedAdmin`.

Perfis compartilham `AppSession`, `session.user`, `SessionManager`, `showCucoSignOutSheet`, `PreferenceService`; `Gabriel`/`Ana` dados dinâmicos seed próprios; Gabriel não `if`. `Colaborador` perfil; `Colaboradora` server `cargo` Ana; `Administrador`. `role=collaborator` vs `role=admin`; `manager` não admin. `Sair da conta`, não `Sair`/`Confirmar` no botão principal (`Sair` confirma sheet); `Profile` signOut `POST auth/logout`, admin `onSignOut`; preferências admin `SettingsCard`. `Notificações` `Marcar lidas`, não `Marcar como lida`. `Ponto`. `Registrar saída`. `Voltar à lista`.

## Testes

`flutter analyze`, `flutter test`, `cd packages/design_system && flutter analyze && flutter test`, `cd mock_server && node --test`, `node --test` `npm start`, `git diff --check`, `flutter test integration_test/app_test.dart -d flutter-tester --dart-define=API_BASE_URL=http://localhost:3000/api/v1`, `flutter test packages/design_system`, sample `flutter analyze`. `flutter test -d chrome` não substitui integration `flutter-tester`. Current known state this task app **153**, DS **58**, Mock **19**; older README counts stale. TDD `test` RED→GREEN→REFACTOR, no remove tests. `test/fakes`, no `mockito`. `AppTheme.light`, `test_helpers.wrap`, `find.byKey`, `keys`. Coverage not gate. CI app+DS analyze/test only. Details `docs/PADROES-PROJETO.md`, `docs/TESTE-MANUAL.md`, `mock_server/README.md`, `AGENTS.md`, `.github/workflows/flutter.yml`.

## Contribuição

Ver [`CONTRIBUTING.md`](CONTRIBUTING.md): MVVM, Design System, testes TDD, comandos reais, branches e conventional commits, sem push não autorizado.

## Documentação

- `AGENTS.md`
- `CONTRIBUTING.md`
- `docs/04-arquitetura-mvvm.md` MVVM real
- `docs/PADROES-PROJETO.md` padrões + Git + testes + segurança
- `docs/DESIGN-SYSTEM.md`, `docs/02-design-system.md`, `packages/design_system/README.md`, `packages/design_system/example`
- `docs/03-api-contracts.md` + `mock_server/README.md` + `docs/propostas/ADMIN-MVP-CONTRATO.md` histórico/admin
- `docs/TESTE-MANUAL.md`, `integration_test`, `docs/propostas/SPRINT-3-PLANO.md`
- `docs/01-tema-e-prototipo.md`, `docs/05-direcao-visual.md` legado v3, `docs/PLANO-MUDANCA-V4.md`, `docs/SPRINT-2-PLANO.md`, `docs/ANALISE-ECC-PROTOTIPO.md`, `docs/WIREFRAMES.md`, `docs/wireframes*.html`, `docs/propostas` históricos; **não usar como referência atual**; `docs/DESIGN-SYSTEM.md` + `docs/04` + `docs/03` + `docs/PADROES` + este README são atuais. `.opencode/agents`, `.opencode/skills`. `docs/TESTE-MANUAL` snapshots podem ter contagens datadas; `docs/propostas/ADMIN-MVP-CONTRATO` antigo `no admin` não vale hoje. `docs/03` `/admin` atual. `CONTRIBUTING.md`. `docs/05` paleta v3 não usar. `docs/02` `EmptyDivider` não existe. `docs/03` `/notifications/read` não `read-all`. `docs/TESTE-MANUAL` `PATCH /notifications/read`. `docs/03` `ShiftSummary totalHours/weekHours` não `horasNoMes`; admin `horasNoMes`. `docs/03` `Shift` `role` não; `Shift` `collaboratorId`. `docs/03` `AdminEmployee` `name/nome/email/role/cargo/dadosDemonstracao/escalas/schedules/horasNoMes/ponto/trocas`. `docs/DESIGN-SYSTEM.md` `showCucoConfirmSheet`/`showCucoSignOutSheet`. `docs/DESIGN-SYSTEM.md` `AppSemanticColors`. `docs/PADROES` security reflete `appSession` + secure storage, sem CSP/cookies falsos. `docs/PADROES` `AGENTS` `no contradiction`. `docs/PADROES` teste `docs/TESTE-MANUAL.md`. `docs/04` no ```` ``` ```` extra. `docs/PADROES` `Flutter 3.47.3`. `docs/03` `mock_server` no `package-lock`. `docs/03` `npm audit` no. `docs/PADROES` `no Playwright`. `CONTRIBUTING`. `docs/DESIGN-SYSTEM.md` `CucoLogo` legacy `CustomPainter`, `CucoLockup` `CucoLogoImage`, `CucoToast` não auto 4s, `AppTheme` `showDragHandle`, `Cuco...`. `docs/03` `admin` correction. `docs/PADROES` `AppNavigationBar` app-specific. `docs/PADROES` `_Admin*` app-specific. `docs/DESIGN-SYSTEM.md` `SettingsCard` no LGPD/ajuda. `docs/DESIGN-SYSTEM.md` `AttendanceClock` `locationLabel`,`breakLabel`. `docs/DESIGN-SYSTEM.md` `SwapCard` `onTap`. `docs/DESIGN-SYSTEM.md` `ShiftCalendar`. `docs/DESIGN-SYSTEM.md` `CucoLogoImage`. `docs/PADROES` `MainShell`. `docs/PADROES` `AppNavigator`. `docs/PADROES` `AppNavigationBar`. `docs/PADROES` `ShiftStatus` DS vs domain `ShiftStatus`. `docs/PADROES` `ShiftViewData`. `docs/PADROES` `AppTheme.dark` available. `docs/PADROES` `themeMode.light`. `docs/PADROES` `CSP` not claiming. `docs/PADROES` `MockServer` no contract change. `docs/PADROES` `npm test` no mock `test` script! Mock tests `node --test` `npm start`. `docs/PADROES` `test/unit` no. `docs/PADROES` `tests/e2e` no. `docs/PADROES` `CONTRIBUTING`. `docs/PADROES` `Dart snake_case`. `docs/PADROES` `camelCase Dart`. `docs/PADROES` `PT-BR domain`. `docs/PADROES` `commit`. `docs/PADROES` `no push`. `docs/PADROES` `no amend`. `docs/PADROES` `no indiscriminate git add`. `docs/PADROES` `git diff --cached`. `docs/PADROES` `conventional`. `docs/PADROES` `main`. `docs/PADROES` `CI`. `docs/PADROES` `80%`. `docs/PADROES` `no removing tests`. `docs/PADROES` `TDD`. `docs/PADROES` `docs`. `docs/PADROES` `MockServer`. `docs/PADROES` `seed`. `docs/PADROES` `historical`.

## Final

Documentação atualizada contra código real; nenhum contrato alterado; sem push.
