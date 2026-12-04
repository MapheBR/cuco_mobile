# 04 — Arquitetura MVVM (estado real)

CUCO é Flutter 3.47.3 / Dart `^3.13.1`, Material 3, app `cuco_mobile`, sem `BuildContext` em ViewModels/Services, sem `mockito`, sem `provider`/`riverpod`/`bloc`/`get_it`. Fluxo real: **View → ViewModel → Service → ApiClient → MockServer**, com **Coordinator** para navegação, **Factory** para DI e **Design System** para apresentação. Não documenta arquitetura idealizada.

## Camadas

```text
lib/
├── main.dart                         # CucoApp MaterialApp + rotas + _protected + _protectedAdmin + SessionBootstrap + ApiClient.onUnauthorized
├── core/
│   ├── config/app_config.dart        # API_BASE_URL + baseUrlFor + requestTimeout 10s + appName CUCO
│   ├── network/api_client.dart       # http.Client + JSON + Bearer + timeout + ApiException + _publicAuthPaths + withToken + dispose
│   ├── network/api_exception.dart    # ApiException + fromResponse + isUnauthorized + network_error/invalid_json
│   └── bootstrap/session_bootstrap.dart # restore token GET /me; 401 clear; network keep token
├── data/models/                      # User AuthResponse Shift ShiftPage ShiftSummary ShiftStatus AdminEmployee AdminEmployeePage
├── data/services/                    # interfaces + HTTP + storage
├── scenes/<nome>/                    # *_view.dart *_view_model.dart *_coordinator.dart *_factory.dart
├── shared/                           # AppSession appSession sessionNotice kSessionExpiredMessage SessionManager AppNavigator AppNavigationBar MainShell MainTabCoordinator activeTab app_events ShiftFormatter ShiftPresentation
└── scenes/admin/                     # AdminArea AdminDashboard AdminEmployeesView AdminEmployeeDetail AdminEmployeesViewModel AdminProfileView AdminSwapsView AdminSwapStatus; no AdminFactory
```

`AppSession` `{user,token}` immutable; `appSession` `ValueNotifier<AppSession?>`; `sessionNotice`. `SessionManager.storage` + `SessionManager.preferences`; `SecureSessionStorage(const FlutterSecureStorage())`; `SharedPreferencesStorage`; `InMemory...` tests; `save`, `saveToken`, `readToken`, `clear`, `clearSession`, `saveLastEmail`, `readLastEmail`. `main(sessionStorage,preferencesStorage)` injection.

## Responsabilidades

| Camada | Faz | Não faz |
|---|---|---|
| **View** `*_view.dart` | `AnimatedBuilder`/`ListenableBuilder`, DS widgets, encaminhar eventos, `Key`, `Semantics`, `StateView`, `_confirmSignOut`, `IndexedStack` admin uses `ListenableBuilder` | HTTP, regra negócio, `BuildContext` em VM, dado fictício |
| **ViewModel** `*_view_model.dart` | `ChangeNotifier`, estado `_isLoading/isLoading/errorMessage`, validação, `notifyListeners`, ações, `copyWith`, `ShiftFormatter`, chamar Service/Coordinator, `dispose`, cancellation where implemented | `BuildContext`, widgets, construir DTO na View, push/pop direto |
| **Model** `data/models` | DTOs `final`, `fromJson`, `toJson` where present, `copyWith` where present, immutability | IO |
| **Service** `data/services` | HTTP + `jsonDecode` + `ApiException` + `Future`, session storage/preferences | Widgets/rotas; nenhuma regra de UI |
| **Coordinator** | `Navigator` `AppNavigator.key`, `pushNamed`, `pushNamedAndRemoveUntil`, `pop`, `activeTab`, `notifyListeners`, `goToLogin`, `open*`, `registerExit` delegation where present | regra negócio, HTTP |
| **Factory** | `abstract final class`, `static Widget make`, DI `ApiClient`, services, coordinator, user/session | UI |
| **Design System** `packages/design_system` | tokens + widgets reutilizáveis, recebe dados formatados | conhecer `Shift`, Services, MockServer, negócio |

### Exceções reais
- `AdminArea` **não tem `AdminFactory`**; rota `/admin` constrói `AdminArea(session: appSession.value!, ...)`.
- `AdminProfileView` (View) instancia `PreferenceService(ApiClient(... token:widget.token))` e guarda `_reminder/_swapAlert` local + `setState` para `SettingsCard`, `GET/PATCH /me/preferences`; `AdminEmployeesViewModel` admin não é `ProfileViewModel`. (Collaborator `ProfileViewModel` usa `PreferenceService`.)
- `MainShell` constrói `HomeFactory`, `ShiftsFactory`, `SwapsFactory`, `ProfileFactory` diretamente; raw `Scaffold` + `SafeArea` + `AppNavigationBar`; `MainShell` não usa `AppScaffold`.
- `AdminArea` `_viewModel = AdminEmployeesViewModel(service: widget.adminService ?? HttpAdminService(client))`, `_coordinator`, `_loadNotifications`, `NotificationsFactory.make`; `notificationsLoader`, `unreadCountLoader`, `adminService`, `coordinator` test injection.
- `CalendarView`/`Attendance`/`Notifications` são pushed routes, not inside `MainShell`; `ShiftDetail` pushed `Shift`.
- `ShiftDetailFactory` `previewShift` fallback offline; `_protected` blocks no session; `ProfileFactory.currentUser`; `UserPreview.fake`; not production data.
- `NotificationsViewModel` `load`, `markAllRead`, `back`, `notices`, `unreadCount`, `isLoading`, `errorMessage`; `NotificationsView` `Marcar lidas`; `notificationRevision`, `swapRevision`, `app_events`.
- `AdminSwapStatus` static mapping, `AdminDashboardSummary` app model; no separate admin Service for dashboard.

## Services (reais)

`AuthService`/`HttpAuthService` `login`, `currentUser`, `logout`.
`ShiftService`/`HttpShiftService` `listShifts`, `summary`, `detail`, `create`, `update`, `confirm`, `remove`; `listShifts(status,page,perPage)`; `ShiftStatus`.
`AdminService`/`HttpAdminService` `listEmployees`, `employee`.
`AttendanceService` `today`, `clock`.
`NotificationService` `list`, `markAllRead`; `NoticeData`, `NotificationSnapshot`.
`PasswordRecoveryService` `request`.
`PreferenceService` `get`, `update`; `PreferencesData`.
`SwapService` `list`, `create`, `cancel`; `SwapData`.
`ShiftService.create/update/remove` + `PreferenceService` etc existem mesmo quando View não chama; **não inventar UI**.
`ApiClient` `_publicAuthPaths = /auth/login + /auth/forgot-password`, `onUnauthorized`, `AppConfig.requestTimeout`, `network_error`, `invalid_json`, `_public...`, `_request`, `_uri`, `_headers`, `withToken`, `_http`, `dispose`.
`SessionStorage` `saveToken`, `readToken`, `clear`; `SecureSessionStorage`, `InMemorySessionStorage`; `PreferencesStorage`, `SharedPreferencesStorage`, `InMemoryPreferencesStorage`. `SessionManager`. No logs PII/token.

## Factories reais

`SplashFactory`, `LoginFactory`, `ServerLoginFactory`, `DefaultServerLogin`, `ForgotPasswordFactory`, `HomeFactory`, `ShiftsFactory`, `CalendarFactory`, `NotificationsFactory`, `ShiftDetailFactory`, `AttendanceFactory`, `SwapsFactory`, `ProfileFactory`. `LoginFactory.make`; `HomeFactory.make(session)`. `ProfileFactory.make(user)`. **No `AdminFactory`, no `AdminAreaFactory`, no `NotificationFactory`, no `AdminProfileFactory`.**

## Coordinators reais

`SplashCoordinator`/`DefaultSplashCoordinator`, `LoginCoordinator`/`DefaultLoginCoordinator`, `ForgotPasswordCoordinator`/`DefaultForgotPasswordCoordinator`, `HomeCoordinator`/`DefaultHomeCoordinator`, `ShiftsCoordinator`/`DefaultShiftsCoordinator`, `CalendarCoordinator`/`DefaultCalendarCoordinator`, `NotificationsCoordinator`/`DefaultNotificationsCoordinator`, `ShiftDetailCoordinator`/`DefaultShiftDetailCoordinator`, `AttendanceCoordinator`/`DefaultAttendanceCoordinator`, `SwapsCoordinator`/`DefaultSwapsCoordinator`, `ProfileCoordinator`/`DefaultProfileCoordinator`, `ProfileCoordinator` used by AdminArea `DefaultProfileCoordinator`, `MainTabCoordinator`. `AppNavigator`. No `AdminCoordinator`; `_select`, `_coordinator.goToLogin`. `appSession` global. `activeTab` `MainTabs`.

`HomeCoordinator`: `openShiftDetail`, `openProfile`, `goToProfile`, `goToLogin`, `openCalendar`, `openShifts`, `openSwaps`, `openNotifications`, `openAttendance`; `DefaultHomeCoordinator`. `HomeViewModel`: `openShift`, `openSwaps`, `openCalendar`, `openAttendance`, `openNotifications`, `signOut`, `registerExit`, `registerPause`. (No `HomeCoordinator.openSwap`, no `HomeCoordinator.openShift`.) `ProfileCoordinator`: `goToLogin`, `goBack`. `DefaultProfileCoordinator` `SessionManager.clear`, `/login`, `canPop`. `ProfileViewModel.back`. `LoginCoordinator`: `goToHome`, `goToForgotPassword`; `DefaultLoginCoordinator` `SessionManager.save`, `saveLastEmail`, `role=='admin'`, `/admin`, `/main`, `pushReplacementNamed`, `/forgot-password`. `ShiftDetailCoordinator`: `back`, `openSwap`, `openAttendance`. `ShiftDetailFactory`. `CalendarCoordinator`, `AttendanceCoordinator.back`, `NotificationsCoordinator.back`, `SwapsCoordinator`, `ShiftsCoordinator.openShiftDetail`. `server_login.dart` separate `ServerLogin`/`DefaultServerLogin` + `ServerLoginFactory` (`kServerLogin`, `_previewUser`, `UserPreview.fake`, `preview-token`, offline preview) — **não `LoginCoordinator`**.

## Estado

ViewModels `extend ChangeNotifier`; `notifyListeners`; `dispose`. `AnimatedBuilder`, `ListenableBuilder`. `MainShell.activeTab`, `MainShell _index`, `_tabs`, `initialTab`, `_select`, `_onActiveTab`; `AdminArea._index`, `_select`, `_viewModel`, `_unreadCount`; `IndexedStack`. Session `ValueNotifier`. `CucoApp` no external state. `AdminDashboard` stateless. `ProfileIdentity` stateless. `_Admin...` private app widgets. `AdminProfileView` Stateful. `ProfileView` Stateful. `NotificationsView` Stateful. `CalendarView` Stateful. `SwapsView` Stateful. `ShiftDetailView` Stateful. `AttendanceView` Stateful. `HomeView` Stateful. `LoginView` Stateful. `AdminEmployeesView` Stateful. `AdminArea` Stateful.

## Reatividade + fluxo

```mermaid
sequenceDiagram
    participant U as Usuário
    participant V as View
    participant VM as ViewModel
    participant S as Service
    participant C as Coordinator
    participant A as ApiClient
    participant M as MockServer
    U->>V: evento
    V->>VM: callback
    VM->>VM: validar + notifyListeners
    VM->>S: operação
    S->>A: HTTP + Bearer
    A->>M: JSON
    M-->>A: response/error
    A-->>S: Model ou ApiException
    S-->>VM: dados
    VM->>VM: estado + notifyListeners
    VM->>C: navegação quando aplicável
    C->>V: Navigator/activeTab
    V-->>U: UI
```

Exemplo real `HomeFactory` (não inventar `userName`, `AppCoordinator`, `AuthSession`):

```dart
abstract final class HomeFactory {
  static Widget make({required AppSession session}) {
    final client = ApiClient(baseUrl: AppConfig.baseUrl, token: session.token);
    return HomeView(
      viewModel: HomeViewModel(
        shiftService: HttpShiftService(client),
        authService: HttpAuthService(client),
        notifications: NotificationService(client),
        attendance: AttendanceService(client),
        user: session.user,
        coordinator: const DefaultHomeCoordinator(),
      ),
    );
  }
}
```

`HttpShiftService` não `ShiftService` concreto injection? VM recebe `ShiftService`. `HttpAuthService`. `AppConfig.baseUrl`. `AppSession`. `DefaultHomeCoordinator`. `NotificationService`, `AttendanceService`. `appSession`. `_protected`. `_protectedAdmin`.

`MainShell` não `AppScaffold`; `AppNavigationBar` app-specific `lib/shared`. `AppScaffold` DS por cena. `AppNavigationBar` labels/icons. `MainTabs` routes `/main`,`/home`,`/shifts`,`/swaps`,`/profile`. `main.dart` `/main`, `/home`, `/shifts`, `/swaps`, `/profile`, `/admin`, `/calendar`, `/notifications`, `/attendance`, `/shift-detail`, `/login`, `/forgot-password`, `/splash`. `_protected`, `_protectedAdmin`, `role=='admin'`. no `manager`. no `Slice B`. no server role trust. `_protectedAdmin` doesn't recheck server each time; server rechecks.

## Perfis / admin real

Mesma `AppTheme`, `AppScaffold`, `AppNavigationBar`, `AppButton`, `ProfileIdentity`, `SettingsCard`, `showCucoSignOutSheet`, `Card`, `StateView`, `AppSpacing`, `AppRadius`, `AppTypography`, `AppColors`, `CucoWordmark`, `AppEntrance`, `ShiftTimelineTile`, `SwapCard`, `NotificationTile`, `AppAvatar`. Collaborator `MainShell` vs `AdminArea` separate; admin no `MainShell`. Collaborator roleLabel `Colaborador`; admin `Administrador`; server `cargo`.

Admin `AdminArea` `AppScaffold title CUCO`, `NotificationBell`, `NotificationsFactory`, `AppNavigationBar`, `_labels`. `AdminDashboard`, `AdminEmployeesView`, `AdminSwapsView`, `AdminProfileView`. `AdminEmployeesViewModel`. `_loadDashboard` `GET /admin/employees` + `GET /admin/employees/{id}`, filter `role==collaborator`, `AdminDashboardSummary`, `_employeeDetails`, `upcomingShifts`, `_swaps`, `_dashboardPartial`, failed details; `ShiftStatus.confirmed` name `confirmed`; `horasNoMes`; `ShiftFormatter.hours`; `_swaps`; `take(3)` in area. `_select(1)`. no `/admin/dashboard`. `AdminService`. `AdminSwapStatus`. `AdminProfileView` `PreferenceService`, `_protectedAdmin`, `onSignOut`. Admin no `Funcionários` collaborator scene; no `Escalas` admin tab; no admin create/edit/delete; no admin ponto write; no admin `Slice B`.

`ShiftPresentation.toViewData` `Shift`→`ShiftViewData`. `ShiftViewData.collaboratorName`; `ShiftTimelineTile` no `showCollaborator`; `admin_dashboard` no employee names; `AdminEmployeeDetail` separate names. no `_AdminQuickActions` reuse of `QuickActions` (labels differ; app-private duplicate style documented). no new DS.

## Auth/permissions/errors/server

`_protected`, `_protectedAdmin`, `LoginCoordinator`, `DefaultLoginCoordinator`, `role=='admin'`, `appSession`, `SessionManager`, `SessionBootstrap`, `ApiClient.onUnauthorized`, `_publicAuthPaths`, `401`, `kSessionExpiredMessage`, `sessionNotice`, `pushNamedAndRemoveUntil`. `POST auth/logout` not server token invalidation; local `SessionManager.clear`; admin `goToLogin`. `403` admin + `forbidden`, `404`, `422`, `423`, `400 invalid_json`, `network_error`, `ApiException`, `StateView.error`, retry. `ApiClient` doesn't retry; `SessionBootstrap` network doesn't clear. `MockServer` CORS permissive + no prod security. `currentUser` token `users`, `sessionUserId`, `publicUser`, `_protected` `_protectedAdmin`, `authorized`, `forbidden`, `hoursThisMonth`, `adminEmployee`, `adminSummary`, `_public...`. `Login` `POST`, `423`, `retryAfter`, `MAX_LOGIN_ATTEMPTS`, `LOCKOUT_WINDOW_MS`, `failedAttempts`, `publicUser`, `password` not returned, `dadosDemonstracao`. no secrets.

## Convenções

`snake_case` files/identifiers, `PascalCase` classes, `camelCase` Dart members, `const`, `final`, `typedef`, `@override`, `abstract interface class`, `abstract final class`, `extends ChangeNotifier`, `StatelessWidget`/`StatefulWidget`, `copyWith`, `List.unmodifiable`, `toList(growable:false)`, `whereType`, no mutation. Domain PT-BR. `docs/02`, `docs/DESIGN-SYSTEM.md`, `docs/PADROES`, `docs/03`. `_` private. `AppSpacing`, `AppRadius`, `AppTypography`, `AppColors`, `AppSemanticColors`, no hardcoded visual values when token exists; known exceptions `QuickActions` `height68/fontSize11`, `_Admin...`, `NextShiftHero`, `CucoToast`, legacy, `AppTheme`, `CucoLogo`, not new DS. `AppNavigationBar`.

## Testes

`test/viewmodels`, `test/services`, `test/models`, `test/core`, `test/shared`, `test/scenes`, `test/fakes.dart`, `test/fakes_prototype.dart`, `packages/design_system/test` + `test_helpers.wrap`, `mock_server/test`, `integration_test`. TDD RED/GREEN/REFACTOR. `flutter analyze`, `flutter test`, `cd packages/design_system`, `node --test`, `git diff --check`. See `docs/PADROES-PROJETO`. Known divergences `docs/PADROES`. no contradiction `Contributing`.
