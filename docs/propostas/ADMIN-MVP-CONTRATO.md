# Contrato proposto — MVP Administrador CUCO

> **DOCUMENTO HISTÓRICO / PROPOSTA ANTIGA.** Não representa o estado atual. O admin **já está implementado**: `/admin`, `AdminArea`, `_protectedAdmin role=='admin'`, `GET /api/v1/admin/employees`, `GET /api/v1/admin/employees/{id}`, role enforcement `forbidden`, `AdminDashboard`, `AdminEmployeesView`, `AdminSwapsView`, `AdminProfileView`. **Nenhum contrato novo desta proposta foi aplicado; nada foi alterado no servidor.** Estado atual ver `docs/03-api-contracts.md`, `docs/04-arquitetura-mvvm.md`, `docs/PADROES-PROJETO.md`, `README.md`, `mock_server/server.js`. `docs/propostas` não vence código/testes. `notificationRevision`, `swapRevision`, `PATCH /notifications/read`, `PATCH /me/preferences`, `DELETE /swaps/:id`, `POST /auth/forgot-password`, `GET /attendance/today`, `POST /attendance/clock`, `GET /shifts/summary`, `POST /shifts/{id}/confirm`; no `read-all`, no `PATCH Object.assign`, no `notificationsRevision`, no `no admin UI`, no `no role enforcement`, no `Fase2 needed`, no `Slice B`. `mock-jwt`, `cuco123`, no `manager`. `PATCH` strips.

**Status histórico:** **proposta — Fase 1, não implementado.**
**Fase:** `FASE 1 MVP administrador`, registro final sem alteração de código/testes/MockServer.
**Demo:** **Chrome**. **Push:** não. **Pare e aguarde aprovação antes da Fase 2.**
**Repo:** `C:\Users\Suporte Tecnova\Desktop\cuco_mobile`.
**MockServer oficial:** `mock_server/server.js`, Node puro, `http://localhost:3000`, API `http://localhost:3000/api/v1`. Não integrar FastAPI.
**Reprodução atual (não alterada):** `cd mock_server && npm start` + `flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:3000/api/v1`.
**Nenhuma alteração de código, testes, contrato implementado, nem `mock_server/server.js`.**

---

## Agentes e skills usados

**Agentes solicitados `design-architecture`, `design-api-design`, `design-data-model` não existem** no `subagent` disponível; `opencode.models` não retornou modelos com esses nomes. Uso somente leitura com agentes disponíveis e skills carregadas. Não foi feito `git push`.

| Pedido | Agente disponível usado | Sessão | Skill usada + caminho |
|---|---|---|---|
| `design-architecture` | `architect` | `ses_dc89bd0bcffeddsogywarGiBup` | `architecture-decision-records` — `C:\Users\Suporte Tecnova\Desktop\VORNIA\node_modules\ecc-universal\skills\architecture-decision-records\SKILL.md` |
| `design-api-design` | `architect` | `ses_dc89bd0b9ffePuKbIQWYjxfK42` | `api-design` — `C:\Users\Suporte Tecnova\Desktop\VORNIA\node_modules\ecc-universal\skills\api-design\SKILL.md` |
| `design-data-model` | `database-reviewer` | `ses_dc89bd0b3ffeEQPaN9u2mFCnQe` | `database-migrations` — `C:\Users\Suporte Tecnova\Desktop\VORNIA\node_modules\ecc-universal\skills\database-migrations\SKILL.md` |

Skills também informadas no resultado: `architecture-decision-records` base `...\VORNIA\node_modules\ecc-universal\skills\architecture-decision-records`; `api-design` base `...\VORNIA\node_modules\ecc-universal\skills\api-design`; `database-migrations` base `...\VORNIA\node_modules\ecc-universal\skills\database-migrations`. **Arquivo único criado nesta fase:** `docs/propostas/ADMIN-MVP-CONTRATO.md`.

---

## 1. Leitura atual — `mock_server/server.js`

### Modelo de usuário atual

`server.js` tem um único `user` constante, `password`, `token`, `failedAttempts`. Não há tabela `users`, `users[]`, `usersByToken`, `role` check, `userId` global, ou separação admin.

- `user-1` `Ana Ribeiro`, `ana@cuco.com.br`, `role:'collaborator'`, `id:'user-1'`. `mock_server/server.js:8-13`.
- `password = 'cuco123'`. `mock_server/server.js:14`. **fixture de teste, não credencial real.**
- `token = 'mock-jwt-user-1'`. `mock_server/server.js:15`.
- `MAX_LOGIN_ATTEMPTS = 5`, `LOCKOUT_WINDOW_MS = 60 * 1000`. `mock_server/server.js:16-17`. `failedAttempts` por e-mail. `mock_server/server.js:19-20`.
- `authorized(req)` só compara `header === Bearer ${token}`. `mock_server/server.js:207-210`. Nenhuma leitura server-side de `role`, `userId`, `employeeId`. `mock_server/server.js:328-333`.
- `POST /api/v1/auth/login` só aceita Ana + `cuco123`, retorna `user`. `mock_server/server.js:267-307`. `423 too_many_attempts` + `retryAfter`. `mock_server/server.js:289-298`. `401 invalid_credentials`. `mock_server/server.js:298`.
- `GET /api/v1/me` retorna o mesmo `user`. `mock_server/server.js:339-341`.

### Rotas atuais completas

Base `/api/v1`. `send` JSON; `fail` `error.code`,`message`,`details`,`retryAfter`. `mock_server/server.js:173-187`. `readJson`. `mock_server/server.js:189-205`. `headers` CORS `*`, `GET, POST, PATCH, DELETE, OPTIONS`, `Content-Type, Authorization`. `mock_server/server.js:166-171`. `OPTIONS` → **204**. `mock_server/server.js:257`. `GET /health` → `{"status":"ok","service":"cuco-mock-server","version":"1.0.0"}`. `mock_server/server.js:259-265`. Unknown `/api/v1/*` → **404 `not_found`**. `mock_server/server.js:568`. Unknown fora `/api/v1/` → **404 `not_found`**. `mock_server/server.js:328-329`. Missing/invalid `Authorization` → **401 `unauthorized`**. `mock_server/server.js:331-333`. `POST /api/v1/auth/login`, `POST /api/v1/auth/forgot-password`, `GET /health`, `OPTIONS` não exigem token. `POST /api/v1/auth/logout` **exige** token. `mock_server/server.js:328-337`. Delay `DELAY_MS`. `mock_server/server.js:571-579`. Listen `PORT`. `mock_server/server.js:581-585`.

| Método | Rota | Observação atual | Citação |
|---|---|---|---|
| `OPTIONS` | `*` | 204; `Access-Control-*`. | `mock_server/server.js:257`, `:166-171` |
| `GET` | `/health` | público; não `/api/v1`. | `:259-265` |
| `POST` | `/api/v1/auth/login` | público; `email`,`password`; `422`,`401`,`423`. | `:267-307` |
| `POST` | `/api/v1/auth/forgot-password` | público; resposta neutra `202`. **Não `/auth/password-recovery`.** | `:309-326`; `lib/data/services/password_recovery_service.dart:9-14` |
| `POST` | `/api/v1/auth/logout` | protegido; **204**. | `:335-337`; `lib/data/services/auth_service.dart:40-42` |
| `GET` | `/api/v1/me` | protegido; `user`. | `:339-341`; `lib/data/services/auth_service.dart:32-37` |
| `GET` | `/api/v1/me/preferences` | protegido; global `preferences`. | `:343-345`. |
| `PATCH` | `/api/v1/me/preferences` | protegido; `reminder`,`swapAlert` boolean; `Object.assign`. **Não `PUT`.** | `:347-361`. |
| `GET` | `/api/v1/notifications` | protegido; `items`,`unreadCount`; global. | `:363-368`. |
| `PATCH` | `/api/v1/notifications/read` | protegido; marca todas; `unreadCount:0`. **Não `/read-all`.** | `:370-375`. |
| `GET` | `/api/v1/swaps` | protegido; `items`. | `:379-381`. |
| `POST` | `/api/v1/swaps` | protegido; `title`,`subtitle`; 422; `status:'awaiting'`; **201**. | `:383-410`. |
| `DELETE` | `/api/v1/swaps/{id}` | protegido; **204**; remove. **Não `POST /swaps/{id}/cancel`.** | `:412-418`. |
| `GET` | `/api/v1/attendance/today` | protegido; `attendance`. | `:420-422`. |
| `POST` | `/api/v1/attendance/clock` | protegido; `action` `entry|break|exit`; `time` `HH:mm`; `worked`. | `:424-454`. |
| `GET` | `/api/v1/shifts/summary` | protegido; `total`,`confirmed`,`pending`,`cancelled`,`totalHours`,`weekHours`. | `:456-458`, `summary()` `:220-234`. |
| `GET` | `/api/v1/shifts` | protegido; `status`,`from`,`to`,`page`,`perPage`; `items`,`page`,`perPage`,`total`,`totalPages`. **Sem `userId`.** | `:460-485`. |
| `GET` | `/api/v1/shifts/{id}` | protegido; `Shift`. **Sem ownership.** | `:490-494`. |
| `POST` | `/api/v1/shifts` | protegido; `title`,`sector`,`date`,`startTime`,`endTime`; `notes`; `status`; `collaboratorId`,`collaboratorName`; **201**. | `:496-528`. |
| `PATCH` | `/api/v1/shifts/{id}` | protegido; spread body; `id` preserved; **sem ownership**. | `:530-542`. |
| `POST` | `/api/v1/shifts/{id}/confirm` | protegido; `pending→confirmed`; `409 invalid_state`. | `:544-558`. |
| `DELETE` | `/api/v1/shifts/{id}` | protegido; **204**; sem ownership. | `:560-566`. |

**Rotas que não existem hoje e não devem ser tratadas como existentes:** `/api/v1/users*`, `GET /notifications/read-all`, `POST /notifications/read-all`, `PATCH /notifications/read-all`, `POST /api/v1/swaps/{id}/cancel`, `POST /api/v1/auth/password-recovery`, `PUT /api/v1/me/preferences`, `GET /api/v1/me/preferences/{id}`. `docs` antigas não vencem `server.js` nem `lib/`.

### Onde `shifts`, `attendance`, `swaps`, `notifications`, `preferences` estão ligados à Ana

**Ana (`user-1`, `ana@cuco.com.br`, `Ana Ribeiro`, `collaborator`) é hoje a única dona efetiva.** `user-1` vem de `user`. `mock_server/server.js:8-13`. App single-user: `lib/scenes/profile/profile_factory.dart:16-21`, `lib/scenes/shift_detail/shift_detail_factory.dart:23-24`, `lib/scenes/login/user_preview.dart:5-10`.

#### `shifts`

- Seed `shifts`, seis escalas `shift-001`…`shift-006`, **todas** `collaboratorId: user.id`, `collaboratorName: user.name`. `mock_server/server.js:85-164`, especificamente `:94`,`:107`,`:120`,`:133`,`:146`,`:159`. `user-1` `:8-13`.
- `shift-001` `shift-003` `confirmed`, `shift-004` `shift-005` `pending`, `shift-002` `confirmed`, `shift-006` `cancelled`. `mock_server/server.js:85-164`.
- `summary()` `shifts.filter`, `totalHours`, `weekHours` sobre **todo** `shifts`, sem `userId`. `mock_server/server.js:220-234`. `hoursOf` `startTime/endTime`, overnight `+24h`. `mock_server/server.js:212-218`.
- `GET /shifts`, `GET /shifts/summary`, `GET /shifts/{id}` não filtram por `collaboratorId`. `mock_server/server.js:456-494`.
- `POST /shifts` define `collaboratorId: user.id`, `collaboratorName: user.name`. `mock_server/server.js:521-522`. **Ana** recebe nova escala.
- `PATCH`, `POST confirm`, `DELETE` não verificam dono. `mock_server/server.js:530-566`.
- `collaboratorId`,`collaboratorName` em `lib/data/models/shift.dart:34-52`, `:64-81`. `ShiftService`. `lib/data/services/shift_service.dart:40-105`.
- `ShiftDetailFactory.previewShift` `collaboratorId:'user-1'`, `collaboratorName:'Ana Ribeiro'`. `lib/scenes/shift_detail/shift_detail_factory.dart:14-27`.
- `ShiftsFactory`, `ShiftDetailFactory` usam só `appSession.value?.token`, sem `userId`. `lib/scenes/shifts/shifts_factory.dart:16`, `lib/scenes/shift_detail/shift_detail_factory.dart:29-36`. `ShiftsViewModel`. `lib/scenes/shifts/shifts_view_model.dart`.
- App atual consulta `GET /shifts`, `GET /shifts/summary`, `GET /shifts/{id}`, `POST/PATCH/DELETE`, `POST confirm`. `lib/data/services/shift_service.dart:40-105`. App `Shifts` filtro `status`. `lib/scenes/shifts/shifts_view_model.dart`.

#### `attendance`

- `let attendance = { date, entry:'08:00', break:null, exit:null, worked:null, location:'Recepção' }`, **único global**, não por usuário. `mock_server/server.js:67-74`.
- `GET /api/v1/attendance/today` retorna esse global. `mock_server/server.js:420-422`.
- `POST /api/v1/attendance/clock` `...attendance`, `[body.action]: time`, `worked`. `mock_server/server.js:424-454`. Não tem `userId`. **Ana** hoje é dona da sessão, mas não há dono no registro.
- App `AttendanceService.today`, `clock`. `lib/data/services/attendance_service.dart:37-46`. `AttendanceData`. `lib/data/services/attendance_service.dart:3-29`. `AttendanceFactory`. `lib/scenes/attendance/attendance_factory.dart:16`. `Home` `attendance.today`, `Registrar saída`, `AttendanceService.clock('exit')`. `lib/scenes/home/home_factory.dart:17-24`, `lib/data/services/attendance_service.dart:40-45`. `ShiftDetail` `openAttendance` `/attendance`. `lib/scenes/shift_detail/shift_detail_coordinator.dart:24-26`. App usa só token.
- `POST /api/v1/attendance` antigo **não** é rota atual; atual é `POST /api/v1/attendance/clock`. `GET /api/v1/attendance/today`. `mock_server/server.js:420-454`. Não quebrar atual.

#### `swaps`

- `swaps` iniciais `swap-1`,`swap-2`, `status awaiting|accepted`, `subtitle` texto `Para Carlos Mendes`,`Para Júlia Santos`. `mock_server/server.js:50-65`. **Sem `userId`, `requestedBy`, `targetUserId`, dono.** `subtitle` não é conta vinculada.
- `swap-1` **awaiting**; `swap-2` **accepted**. `mock_server/server.js:50-65`. `GET /swaps`. `mock_server/server.js:379-381`.
- `POST /swaps` cria `swap-N`, `awaiting`, sem dono. `mock_server/server.js:401-409`. `DELETE /swaps/{id}`. `mock_server/server.js:412-418`.
- **Cancelar troca não desfaz `status` da escala.** `DELETE` só remove `swaps`. `mock_server/server.js:412-418`, `:544-558`.
- App `SwapService` `SwapData` id/title/subtitle/status; `list`,`create`,`cancel` → `DELETE`. `lib/data/services/swap_service.dart:3-51`. `SwapsFactory`. `lib/scenes/swaps/swaps_factory.dart:16`. App só token. `SwapRequestSheet` candidatos vazios. `C3`.
- `Carlos Mendes`,`Júlia Santos` em notifications/subtitle são dados de demonstração, **não** seed users desta proposta. `mock_server/server.js:35`,`:61`,`:64`. Não criar `user-4/5`. Não inventar `requestedBy` para eles.

#### `notifications`

- `notifications` três itens `notice-1`,`notice-2`,`notice-3`, `title`,`body`,`type shift|swap|attendance`,`read`,`createdAt`, **global**. `mock_server/server.js:22-48`. **Sem `userId`.**
- `notice-1` **unread** `Escala publicada` `Sua escala de sábado foi publicada.`; `notice-2` **unread** `Troca solicitada` `Carlos Mendes aceitou cobrir seu turno.`; `notice-3` **read** `Ponto registrado` `Entrada registrada às 08:00.`. `mock_server/server.js:23-47`.
- `GET /notifications`. `mock_server/server.js:363-368`. `PATCH /notifications/read` marks every `read=true`, `unreadCount:0`. `mock_server/server.js:370-375`. **Não `read-all`.**
- App `NotificationService`. `lib/data/services/notification_service.dart:3-56`. `NoticeData`. `lib/data/services/notification_service.dart:3-33`. `markAllRead` `PATCH /notifications/read`. `lib/data/services/notification_service.dart:53-55`. `NotificationsViewModel`. `lib/scenes/notifications/notifications_view_model.dart`. `Home` sino `unreadCount`. `lib/scenes/home/home_factory.dart:17-24`, `lib/scenes/home/home_view.dart:43`. `C4`.
- `notificationRevision`, `swapRevision`. `lib/shared/app_events.dart`. `NotificationService`. `lib/data/services/notification_service.dart`. App usa só token. `NotificationsFactory`. `lib/scenes/notifications/notifications_factory.dart:16`.

#### `preferences`

- `const preferences = { reminder:true, swapAlert:true }`, **único global**, sem `userId`. `mock_server/server.js:76`. `GET /me/preferences`. `:343-345`. `PATCH /me/preferences`, só `reminder`,`swapAlert`, `Object.assign`. `:347-361`.
- `PreferenceService`. `lib/data/services/preference_service.dart:1-40`. `PreferencesData reminder`,`swapAlert`. `lib/data/services/preference_service.dart:3-39`. `PreferenceService` só token. `ProfileFactory`. `lib/scenes/profile/profile_factory.dart:23-32`. `ProfileViewModel`. `lib/scenes/profile/profile_view_model.dart`.
- **Ana** hoje é usuária da sessão; mas preferências não são guardadas por `userId`. `preferences` não é `shared_preferences` local. `SessionStorage` só token. `lib/data/services/session_storage.dart`. `SessionManager` só `lastEmail`. `lib/shared/session_manager.dart:5-29`. `shared_preferences` só e-mail.
- `reminder`,`swapAlert` `true`. `mock_server/server.js:76`. `GET/PATCH`. No admin em Fase1.

---

## 2. Leitura atual — `lib/`: single-user assumptions

### `AppSession`

- `AppSession` só `user`,`token`. `lib/shared/app_session.dart:5-10`. `appSession` process-wide `ValueNotifier<AppSession?>`. `lib/shared/app_session.dart:13-14`. Null = not signed in. `kSessionExpiredMessage`. `:16-20`.
- `User` id/name/email/role. `lib/data/models/user.dart:1-43`. **role currently `collaborator` or `manager`, not `admin`.** `lib/data/models/user.dart:14-15`. `User.fromJson` `role ?? 'collaborator'`. `:19-25`. `isManager => role == 'manager'`. `:17`. **No `isAdmin`. No server verification. No `cargo`. No `dataDemonstracao`.**
- `role` vem de `GET /me`/login no server hoje, mas **nenhuma rota verifica**. Cliente nunca pode forjar role porque server não lê, mas também não há admin. Fase proposta: server-side role.

### `ApiClient`

- `ApiClient` `baseUrl`, `token`, `_http`. `lib/core/network/api_client.dart:12-27`. `withToken`. `:29-30`. `_uri`. `:32-40`. `_headers` `Content-Type`, `Accept`, `Authorization: Bearer`. `:42-52`. **No `userId`. No `role`. No `employeeId`. No tenant. No `X-Role`.**
- `GET/POST/PATCH/DELETE`. `:54-63`. `_request`. `:65-113`. `_publicAuthPaths` `/auth/login`,`/auth/forgot-password`. `:17-20`. `401` onUnauthorized except public auth. `:99-101`. `onUnauthorized`. `:13-15`. `network_error`. `:82-90`. `ApiException`. `:109-112`.
- `AppConfig.baseUrl`. `lib/core/config/app_config.dart`. `API_BASE_URL`. `baseUrlFor`. `requestTimeout`.
- Factories always token `appSession.value?.token`, **same `ApiClient` shape for every user**. `HomeFactory`. `lib/scenes/home/home_factory.dart:15-25`. `ShiftsFactory`. `lib/scenes/shifts/shifts_factory.dart:16`. `SwapsFactory`. `lib/scenes/swaps/swaps_factory.dart:16`. `AttendanceFactory`. `lib/scenes/attendance/attendance_factory.dart:16`. `NotificationsFactory`. `lib/scenes/notifications/notifications_factory.dart:16`. `PreferenceService`. `ProfileFactory`. `lib/scenes/profile/profile_factory.dart:23-32`. `ShiftDetailFactory`. `lib/scenes/shift_detail/shift_detail_factory.dart:29-36`. `CalendarFactory`. `lib/scenes/calendar/calendar_factory.dart:16`. `ForgotPasswordFactory`. `lib/scenes/forgot_password/forgot_password_factory.dart:16`. `SessionBootstrap`. `lib/core/bootstrap/session_bootstrap.dart`. `HttpAuthService`. `lib/data/services/auth_service.dart`.
- **No admin service, no `GET /admin/employees`.**

### Roteamento single-user

- `SessionBootstrap.restore` token → `auth.currentUser(token)` → `AppSession(user,token)`. `lib/core/bootstrap/session_bootstrap.dart:16-31`. `GET /me`. `lib/data/services/auth_service.dart:32-37`. `401` clears; network keeps token. `:23-30`.
- `main` `restored != null ? '/main' : '/splash'`. `lib/main.dart:59`. `SessionManager.save(AppSession(user,token))`. `lib/scenes/login/login_coordinator.dart:19-23`. `pushReplacementNamed('/main')`. `:22`.
- `MaterialApp` routes. `lib/main.dart:72-129`. `_protected` **only checks `appSession.value == null`, not role.** `lib/main.dart:134-138`. No admin route.
- Named shell routes `/main`,`/home`,`/shifts`,`/swaps`,`/profile` each build **new `MainShell`**. `lib/main.dart:87-118`. `MainShell` fixed four tabs `Home`,`Shifts`,`Swaps`,`Profile`. `lib/shared/main_shell.dart:11-51`. `MainTabs.home=0`,`shifts=1`,`swaps=2`,`profile=3`. `lib/shared/main_tab_coordinator.dart:4-19`. `activeTab`. `MainShell`. `IndexedStack`.
- `ProfileFactory.make(user)` uses `appSession.value` token. `lib/scenes/profile/profile_factory.dart:23-32`. `MainShell` `ProfileFactory.make(user: widget.session.user)`. `lib/shared/main_shell.dart:50`. `ProfileFactory.currentUser` fallback `user-1 Ana`. `lib/scenes/profile/profile_factory.dart:15-21`.
- `HomeFactory.make(session)`. `lib/scenes/home/home_factory.dart`. `HomeViewModel user`. `session.user`. `Home`. `Olá`. `lib/scenes/home/home_view_model.dart`, `lib/scenes/home/home_view.dart`.
- **`UserPreview.fake`** `id user-preview`, `Ana`, `ana@cuco.com.br`, `collaborator`, `preview-token`. `lib/scenes/login/user_preview.dart:5-10`. `DefaultServerLogin`. `lib/scenes/login/server_login.dart:14-32`. **Offline preview not MockServer seed.**
- `DefaultServerLogin` returns `AuthResponse(token preview-token, Bearer, expiresIn 3600, user UserPreview.fake)`. `lib/scenes/login/server_login.dart:19-31`. `LoginFactory` default real `ServerLoginFactory.http`. `lib/scenes/login/login_factory.dart:10-20`.
- `ShiftDetailFactory.previewShift` `shift-001`,`user-1`,`Ana`. `lib/scenes/shift_detail/shift_detail_factory.dart:14-27`. `/shift-detail` fallback preview. `lib/main.dart:122-128`.
- `ProfileFactory.currentUser`. `lib/scenes/profile/profile_factory.dart:15-21`.
- `ShiftsFactory` no user filter. `lib/scenes/shifts/shifts_factory.dart`. `SwapsFactory`. `NotificationsFactory`. `AttendanceFactory`. `PreferenceService`.
- `SessionManager.clear`. `appSession=null`, clear storage. `lib/shared/session_manager.dart:25-29`. `DefaultProfileCoordinator.goToLogin`. `lib/scenes/profile/profile_coordinator.dart:16-22`. `ApiClient.onUnauthorized`. `lib/main.dart:48-57`.
- `appSession` not trusted for server authorization; **server must recheck**. `role` in `User` not enough. `isManager` `manager` not `admin`.

### Single-user data bindings app

- `Shift.collaboratorId`,`collaboratorName`. `lib/data/models/shift.dart`. `user-1`,`Ana`. `ShiftDetailFactory`. `ShiftService`.
- `AttendanceService` no userId; `AttendanceData`. `lib/data/services/attendance_service.dart`.
- `SwapData` no `userId`; `SwapService`. `lib/data/services/swap_service.dart`.
- `NoticeData` no `userId`; `NotificationService`. `lib/data/services/notification_service.dart`.
- `PreferencesData` no `userId`. `lib/data/services/preference_service.dart`.
- `GET /me`. `GET /me/preferences`. no other user.

---

## 3. Seed dos três usuários — dados de demonstração

**Fase 1 proposta; não altera `mock_server/server.js`.** `cuco123` **fixture de teste, não credencial real**. `passwordHash` em produção, nunca senha em claro. `role` server-side. `dadosDemonstracao=true`. `mock restart resets`. `MockServer` in-memory. `token` proposto `mock-jwt-user-1`,`mock-jwt-user-2`,`mock-jwt-user-3`, `mock` não production. **Demo Ana atual permanece.**

| id | nome | email | role | cargo | senha teste | dados de demonstração | dono dados atuais | notas |
|---|---|---|---|---|---|---|---|---|
| `user-1` | `Ana Ribeiro` | `ana@cuco.com.br` | `collaborator` | `Colaboradora` | `cuco123` | **dados de demonstração** | **sim** | já existe `id user-1`, `role collaborator`. `mock_server/server.js:8-13`. Ana dona atual `shifts`, `attendance`, `notifications`, `preferences`, `swaps`. |
| `user-2` | `Gabriel Silveira` | `gabriel@cuco.com.br` | `collaborator` | `Colaborador` | `cuco123` | **dados de demonstração** | não | novo usuário proposto. Sem escalas/ponto/trocas/notificações/preferências atuais. Não alterar Ana. |
| `user-3` | `Marcos Moraes` | `marcos@cuco.com.br` | `admin` | `Administrador` | `cuco123` | **dados de demonstração** | não | admin MVP. `GET /admin/employees` lista só Ana+Gabriel, não Marcos. `role` server-side. |

**Ana `user-1`** já `ana@cuco.com.br`,`Ana Ribeiro`,`role collaborator`. `mock_server/server.js:8-13`. `GET /me`. `profile`. `ProfileFactory`. `user-1`.
**Gabriel `user-2`** proposto, `collaborator`, não aparece no app atual.
**Marcos `user-3`** proposto, `admin`, `Marcos Moraes`, `marcos@cuco.com.br`, admin. Não aparece como funcionário na lista admin.
**`manager` atual** `User.isManager` `manager`. Não confundir `manager` com `admin`. `lib/data/models/user.dart:14-17`. Mock não emite `manager`.
**Cargo** `Colaboradora`/`Colaborador`/`Administrador`, separado `role`.

### Ana como dona dos dados atuais

Todos os dados atuais **não-admin** migram logicamente para `userId='user-1'`, sem quebrar `collaboratorId`. Nada implementado agora.

- **shifts:** `shift-001`…`shift-006`, `collaboratorId='user-1'`, `collaboratorName='Ana Ribeiro'`. `mock_server/server.js:85-164`. Backfill `userId=user-1`. Manter `collaboratorId=user-1` alias. `user-1`. `POST /shifts`.
- **attendance:** `attendance` global → `attendanceByUser['user-1']`, `userId='user-1'`, `date`,`entry`,`break`,`exit`,`worked`,`location`. `mock_server/server.js:67-74`,`:420-454`. Ana.
- **swaps:** `swap-1`,`swap-2`, `userId='user-1'`. `mock_server/server.js:50-65`. `requestedBy` alias `user-1`. `subtitle` texto permanece. Carlos/Júlia not users.
- **notifications:** `notice-1`,`notice-2`,`notice-3`, `userId='user-1'`. `mock_server/server.js:22-48`. `unread` Ana.
- **preferences:** `{reminder:true,swapAlert:true}` → `{userId:'user-1',reminder:true,swapAlert:true}`. `mock_server/server.js:76`. `/me/preferences`.
- **auth login `POST /auth/login`, `GET /me`, `GET /shifts*`, `POST/PATCH/DELETE shifts`, `attendance`, `swaps`, `notifications`, `preferences`, `logout`, `forgot-password`.** token currently `mock-jwt-user-1`. Ana.
- `POST /shifts`. `collaboratorId`. `mock_server/server.js:521-522`. Ana.
- `PATCH`. `mock_server/server.js`.
- `attendance`. `mock_server/server.js`.
- `swaps`.
- `notifications`.
- `preferences`.

---

## 4. Modelo de dados proposto — `userId` ownership, sem quebrar endpoints

**Princípio:** **server-derived ownership**. `userId` é sempre da sessão/token no servidor; nunca confiar em `userId`,`employeeId`,`collaboratorId`,`requestedBy`,`role`,`user`,`admin` vindos do cliente. `role` vem do servidor. `userId` em response é informativo; em `PATCH` não pode mudar dono. **No Fase1 código não muda.**

### Entidades

#### `User`

`id`, `nome`/`name`, `email`, `role`, `cargo`, `dadosDemonstracao`, `passwordHash` (prod), `createdAt`, `updatedAt`. `role` `collaborator|admin`. `manager` existente no app não implica `admin`. **role servidor.** `User.role` cliente apenas exibição. `lib/data/models/user.dart`. `mock`. `UserPreview`.

#### `Shift` / `escala`

Existente `id`,`title`,`sector`,`date`,`startTime`,`endTime`,`status`,`collaboratorId`,`collaboratorName`,`notes`,`createdAt`. `lib/data/models/shift.dart`. `mock`.
**Additive:** `userId`. `userId` dono. `collaboratorId` **alias compatível** = `userId`. `collaboratorName`. `userName`. `status`. `horas`. `sector`. `notes`. `createdAt`.
- `userId = collaboratorId`. Backfill `userId='user-1'`, `collaboratorId='user-1'`. `shift-001..006`.
- `POST /shifts`. `userId` server. ignore body `userId`,`collaboratorId`,`collaboratorName`.
- `PATCH`. cannot change `userId`.
- `GET /shifts`, `summary`, `detail`, `confirm`, `DELETE`. `userId`.
- collaborator filtered `userId=session.userId`. `GET /shifts?status...` applied after ownership. **No `userId` query for collaborator.**
- `cancelled`. `hoursOf`.
- **Escala dona `userId`.** Ana current. `Shift`.

#### `Attendance` / `ponto`

Existente `date`,`entry`,`break`,`exit`,`worked`,`location`. `mock`. app `AttendanceData`. `breakTime` app maps `break`.
**Additive:** `userId`, `id`, `entryAt`,`breakAt`,`exitAt`, `worked`, `workedMinutes`, `createdAt`,`updatedAt`. `userId`. `date`. `location`. `entry`,`break`,`exit`.
- current global `attendance` → `attendanceByUser`. `userId='user-1'`. Ana.
- `GET /attendance/today`. `POST /attendance/clock`. `userId` session. `action`. `time`. `worked`.
- **ponto dono.**

#### `Swap` / `troca`

Existente `id`,`title`,`subtitle`,`status`,`createdAt`. `mock`. app `SwapData`. `status awaiting|accepted`, `DELETE`.
**Additive:** `userId`, `requestedBy` alias, `targetUserId` optional, `shiftId`, `fromUserId`, `toUserId`, `requestedAt`,`updatedAt`.
- `userId` dono. `requestedBy=userId`. current `subtitle` not linked.
- `userId='user-1'` current `swap-1`,`swap-2`. Ana.
- `POST /swaps`. `userId` session. `DELETE`. owner/admin. `GET`. `userId`.
- **Cancelar troca não desfaz escala.**
- **troca dona.**

#### `Notification`

Existente `id`,`title`,`body`,`type`,`read`,`createdAt`. `mock`. app `NoticeData`.
**Additive:** `userId`, `readAt`, `updatedAt`.
- `userId` destinatário. `read` per user. `unreadCount` own. `GET /notifications`. `PATCH /notifications/read`. `userId`.
- `notice-1..3`. `user-1`. Ana. `notice-2` Carlos text no `user-2`.
- **notificação dona.**

#### `Preference`

Existente `reminder`,`swapAlert`. `mock`. app `PreferencesData`.
**Additive:** `userId`, `updatedAt`. `userId` PK. `GET/PATCH /me/preferences`. `reminder`,`swapAlert`. `PATCH` only keys, `userId` not. `reminder`,`swapAlert`. `Preference`.
- current global `{reminder:true,swapAlert:true}` → `user-1`.
- **preferência dona.**

### Ownership não quebra contrato existente

- **Não remover** `collaboratorId`. `userId` additive.
- **Não renomear** `name`,`nome` etc. `GET /me`. `User`.
- `GET /api/v1/shifts`, `/summary`, `/detail`, `POST`, `PATCH`, `confirm`, `DELETE`, `attendance`, `swaps`, `notifications`, `preferences`, `auth`, `me` stay.
- Response fields **additive only**. `401`,`403`,`404`,`422`,`423`,`204`,`201`,`202`,`409`.
- `PATCH /notifications/read`. `DELETE /swaps/{id}`. `PATCH /me/preferences`. `POST /auth/forgot-password`. `GET /attendance/today`. `POST /attendance/clock`. `GET /shifts/summary`.
- **Admin novos additive** `GET /api/v1/admin/employees`, `GET /api/v1/admin/employees/{id}`. No existing changes.
- `Ana` demo unchanged. `user-1`. `mock-jwt-user-1`. `cuco123`. `Chrome`. `MockServer`. `#/main`. Four tabs. `C3`. `C4`.

### Conceptual migration/backfill (not implemented)

1. `users` seed. `users` `role`,`cargo`,`dadosDemonstracao`.
2. `shifts` add `userId nullable`; backfill `userId=collaboratorId`; `user-1`; `collaboratorId=userId`.
3. `attendance` add `userId`; backfill `user-1`; unique `(userId,date)`.
4. `swaps` add `userId`; `requestedBy=userId`; `user-1`.
5. `notifications` add `userId`; `user-1`.
6. `preferences` add `userId`; `user-1`.
7. indexes `userId`, `userId+date`, `userId+read`, `userId+status`, etc.
8. no delete Ana. no push. no test changes. **Conceitual only.**

---

## 5. Novos endpoints do admin

**Base `/api/v1`.** **Admin only.** **`role='admin'` server-side.** **401** no token; **403 `forbidden`** collaborator. **No `role` from client.** `GET`. **No break existing.** **Chrome prototype.**

### `GET /api/v1/admin/employees`

**Quem:** somente `role='admin'`, ex `user-3`. `Authorization Bearer <server token>`.
**Lista:** **Ana + Gabriel**, `user-1`,`user-2`. `collaborator`. **Não lista Marcos `user-3`**. `total=2`. **`items`.** No `password`, no `passwordHash`, no `token`, no `cuco123`. `cargo`,`role`,`email`,`nome`.
**Resposta `200`:**

```json
{
  "items": [
    {
      "id": "user-1",
      "nome": "Ana Ribeiro",
      "name": "Ana Ribeiro",
      "email": "ana@cuco.com.br",
      "role": "collaborator",
      "cargo": "Colaboradora",
      "dadosDemonstracao": true,
      "dataDemonstracao": true
    },
    {
      "id": "user-2",
      "nome": "Gabriel Silveira",
      "name": "Gabriel Silveira",
      "email": "gabriel@cuco.com.br",
      "role": "collaborator",
      "cargo": "Colaborador",
      "dadosDemonstracao": true,
      "dataDemonstracao": true
    }
  ],
  "total": 2
}
```

**Erros:** `401 unauthorized`; `403 forbidden` collaborator; `403` role forged ignored/not honored; `404 not_found` unknown. **No `user-3` item.**

### `GET /api/v1/admin/employees/{id}`

**id** `user-1` Ana, `user-2` Gabriel. `user-3` admin not employee listed → `404 not_found`. collaborator → `403`.
**`nome`,`cargo`,`role`,`email`,`id`,`dadosDemonstracao`, `escalas`, `horasNoMes`, `ponto`, `trocas`.**

**`escalas`:** `Shift[]`, `userId=id`, additive `collaboratorId`.
**`horasNoMes`:** number; sum `hoursOf` scheduled hours for shifts in current calendar month `YYYY-MM`, `userId=id`. **`cancelled` excluded in this admin proposal.** Overnight `+24h`. `hoursOf`. Not payroll. `hoursOf`. `totalHours`. `horasNoMes`. `worked`.
**`ponto`:** `AttendanceData|null`, `userId=id`, `date`,`entry`,`break`,`exit`,`worked`,`location`. `GET /attendance/today`. `ponto`.
**`trocas`:** `Swap[]`, `userId=id`, `requestedBy=id`, `status`,`title`,`subtitle`. `Swap`. `trocas`.

**Resposta `200` `user-1` Ana:**

```json
{
  "id": "user-1",
  "nome": "Ana Ribeiro",
  "name": "Ana Ribeiro",
  "email": "ana@cuco.com.br",
  "role": "collaborator",
  "cargo": "Colaboradora",
  "dadosDemonstracao": true,
  "dataDemonstracao": true,
  "escalas": [
    {
      "id": "shift-001",
      "title": "Recepção — Turno da manhã",
      "sector": "Recepção",
      "date": "YYYY-MM-DD",
      "startTime": "08:00",
      "endTime": "16:00",
      "status": "confirmed",
      "userId": "user-1",
      "collaboratorId": "user-1",
      "collaboratorName": "Ana Ribeiro",
      "notes": "Levar crachá.",
      "createdAt": "ISO-8601"
    }
  ],
  "horasNoMes": 40,
  "ponto": {
    "userId": "user-1",
    "date": "YYYY-MM-DD",
    "entry": "08:00",
    "break": null,
    "exit": null,
    "worked": null,
    "location": "Recepção"
  },
  "trocas": [
    {
      "id": "swap-1",
      "title": "Sábado 28",
      "subtitle": "Para Carlos Mendes",
      "status": "awaiting",
      "createdAt": "YYYY-MM-DD",
      "userId": "user-1",
      "requestedBy": "user-1"
    }
  ]
}
```

`horasNoMes:40` **example**, not claim current exact. `escalas` current exact six if no changes. `ponto`. `trocas`. `subtitle`.
**`GET /admin/employees/{id}` is not `GET /me`.** `GET /me`.
**No `GET /admin/employees/user-3`.** `admin` itself not listed.

---

## 6. Autorização

**Colaborador acessa só os próprios dados. Admin acessa lista + detalhes.** `role` vem do servidor, nunca do cliente.

| Sujeito | Recurso | Regra |
|---|---|---|
| no token / invalid | any protected | **401 `unauthorized`.** `authorized`. |
| `collaborator` | `GET /api/v1/me`, `GET /me/preferences`, own `shifts`, own `summary`, own `attendance`, own `swaps`, own `notifications`, own `preferences` | own `userId=session.userId`. |
| `collaborator` | `PATCH/POST/DELETE` own shifts, own attendance, own swaps, own notifications read, own preferences | own. server `userId`. cannot change `role`,`userId`,`collaboratorId`. |
| `collaborator` | `GET /api/v1/admin` or `GET /api/v1/admin/*` | **403 `forbidden`.** `GET /admin/employees`, `GET /admin/employees/{id}` included. |
| `collaborator` | other employee data `/api/v1/admin/employees/{otherId}`, other `shifts`, `attendance`, `notifications`, `swaps`, `preferences` | **403 `forbidden`.** No silent success. no data. `403`. |
| `collaborator` | `role:'admin'`, `admin:true`, `userId`,`employeeId`,`requestedBy`,`collaboratorId` in body/query/header | **ignored/rejected.** `role` server. **role forjado pelo cliente** no effect. |
| `admin` | `GET /api/v1/admin/employees`, `GET /api/v1/admin/employees/{id}` | **200** Ana+Gabriel. `user-3` not listed. |
| `admin` | own `/me`, own data | own. `admin`. no need admin endpoint for own. |
| `admin` | `role` forged? | server role wins. no client role. |
| `admin` | unknown `{id}` | **404 `not_found`.** no PII. |

**`role` from server:** token→session server-side; `role` loaded from server `users`. Not `User.fromJson`, not `appSession`, not body, not query, not `X-Role`, not `role` field, not `isManager`, not `isAdmin` client. `User.isManager` `manager`. `lib/data/models/user.dart:17`. `lib/core/network/api_client.dart:42-52`. `lib/main.dart:134-138`. `mock_server/server.js:207-210`,`:328-333`.
**Collaborator `GET /admin` or `GET /admin/...` `403`,** even if `appSession.value.user.role='admin'` forged client.
**Collaborator `GET /admin/employees/{id}` for any id `user-1`,`user-2`,`user-3` `403`.**
**403 vs 404:** `403` for forbidden access; `404` unknown. **No cross-employee PII in error.**
**Server filters own.** `GET /shifts`. `summary`. `attendance`. `notifications`. `swaps`. `preferences`. `PATCH`. `DELETE`.
**Admin `GET /me`** role admin. no admin route trust.
**No tenant.** `userId`.

---

## 7. O que aparece no app como protótipo

**Fase 1 no app atual (não implementado):**

- **Chrome** `flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:3000/api/v1`. `npm start` `mock_server`. `API_BASE_URL`.
- **Ana** login `ana@cuco.com.br/cuco123`, `user-1`, `Olá, Ana`, `role collaborator`, existing four-tab `MainShell` `/main` `Início`,`Escalas`,`Trocas`,`Perfil`. `lib/main.dart`. `MainShell`. `AppSession`. `Profile`. `ProfileFactory`. `user-1`. `role`.
- **Ana prototype data:** six shifts `shift-001..006`, `notice-1..3`, `swap-1`,`swap-2`, attendance `08:00`, preferences `reminder`,`swapAlert`. `mock_server/server.js`. **não mudar Fase1.**
- **Gabriel/Marcos** not visible in current app; proposal only. `user-2`,`user-3`. no code.
- **Marcos admin MVP proposal:** not current Flutter admin screen. `role admin`, `isManager` `manager`, `_protected`, no `/admin`. `User.isManager`. `lib/main.dart`. **nothing appears admin in app Fase1.**
- **Admin MVP proposed API** `GET /admin/employees`, `GET /admin/employees/{id}`. Not implemented. no UI. no endpoint. no test.
- **`User.role` parsed client-side** `User.fromJson`, `isManager`, `Profile`, `appSession`, but **server must recheck**. `lib/data/models/user.dart`. `ProfileFactory`. `lib/main.dart`. `UserPreview`. `DefaultServerLogin`.
- **offline previews not production:** `UserPreview.fake` `user-preview`,`preview-token`, `DefaultServerLogin`, `ProfileFactory.currentUser` `user-1`, `ShiftDetailFactory.previewShift`, `/shift-detail` fallback. `lib/scenes/login/user_preview.dart`, `lib/scenes/login/server_login.dart`, `lib/scenes/profile/profile_factory.dart`, `lib/scenes/shift_detail/shift_detail_factory.dart`, `lib/main.dart`. No real auth.
- **MockServer prototype:** `npm start`, memory, `cuco123`, `mock-jwt-user-1`, CORS `*`, delay, no persistence. `mock_server/server.js`. **not FastAPI.** `mock restart resets`.
- **Current app data binding** `user-1`, `collaboratorId`, no `userId` filtering, no admin. `Shift`. `SwapData`. `NoticeData`. `PreferencesData`. `AttendanceData`. `AppSession`. `ApiClient`. `MainShell`.
- **C3/C4 unchanged:** `Nenhum colega disponível para cobrir seu turno.`, `Enviar solicitação`, sino `Notificações, N não lidas`, `PATCH /notifications/read`. `SwapRequestSheet`. `NotificationService`. `C4`.
- **Logout/401** `/login`, `SessionManager.clear`, `pushNamedAndRemoveUntil`, `ApiClient.onUnauthorized`. `ProfileCoordinator`. `lib/main.dart`. `login`.
- **prototype not production:** no real `role` check, no PostgreSQL/RLS, no `admin`, no real JWT, no audit. Fase2 implementation needed.

---

## 8. Riscos

### Vazamento entre funcionários

- **current globals:** `attendance`, `notifications`, `preferences`, `swaps`, `shifts`; no `userId`; `GET /shifts`, `summary`, `notifications`, `swaps`, `attendance/today`, `/me/preferences`. `mock_server/server.js`. `GET /shifts/{id}`, `PATCH`, `DELETE`, `POST confirm`, `DELETE swaps`. **No ownership filter.**
- **single `token`.** `authorized` only `Bearer mock-jwt-user-1`. `mock_server/server.js:207-210`. Everyone has Ana. `GET /me`. no multiuser token. no tenant.
- `collaboratorId`,`collaboratorName`,`subtitle`,`requestedBy`,`userId`,`employeeId`,`role` **must not trust client.** `PATCH /shifts`. `POST /shifts`. `PATCH /me/preferences`. `POST /swaps`. no ownership.
- `notifications` `read`, `unreadCount`. `PATCH read`. no per-user. no `userId`.
- `preferences`. no `userId`.
- `attendance`. no `userId`.
- `swap`. no `userId`. `Carlos`,`Júlia` subtitle not owners.
- `admin`. no admin. `_protected`. no role. `GET /admin` no. proposed admin must filter `role=admin`, `userId`. no cross-employee. no `user-3`. no PII errors.
- `UserPreview`, `ProfileFactory.currentUser`, `ShiftDetailFactory.previewShift`, `DefaultServerLogin`, `user-1`,`user-preview`,`preview-token`, `mock-jwt-user-1`. prototype only.
- `AppSession`. `appSession`. `User.fromJson`. `isManager`. client role. **not server trust.**
- `MainShell`. no role. `MainTabs`. no admin.
- **Mitigation:** server-derived `userId`, `role`, filters, 403, no `userId` body, no role body, admin server, no PII errors, audit. **Fase1 no code.**

### Role forjado pelo cliente

- `role` in `User`, `User.fromJson`, `User.toJson`, `User.copyWith`, `isManager`. `lib/data/models/user.dart`.
- `appSession`. `SessionManager.save`. `AppSession`. `profile`.
- `ApiClient` no role. **client can add arbitrary JSON/query/header**, but current server ignores; proposed admin must ignore.
- `_protected` no role. `/admin` no. `manager` not `admin`. `isManager`. `manager`.
- `role ?? collaborator`. `User.fromJson`.
- `UserPreview`, `DefaultServerLogin`, `ProfileFactory`, `ShiftDetailFactory`. fake.
- `PATCH /shifts`. spread body. **could spread role/userId** today. `PATCH`. no ownership.
- `PATCH /me/preferences`. `Object.assign`. currently `reminder`,`swapAlert` only checked, extra keys assigned! `mock_server/server.js:347-361`. proposed `userId` cannot. no role change.
- `POST /swaps`. no `userId`. current. `POST /shifts`. `collaboratorId`. no ownership.
- `GET /me`. server user. `role`. no admin.
- `token`. `authorized`. no signed claims. `mock-jwt-*`. `MockServer`.
- **role vem do servidor, nunca do cliente.** `role` response not request. no `X-Role`. no body `admin`. no `role:'admin'`. no client `isAdmin`. no query `role`. **server-side `requireAdmin`.** **Fase1 no code.**

### Quebra da demo da Ana

- **Ana user-1.** `ana@cuco.com.br`,`Ana Ribeiro`,`cuco123`,`mock-jwt-user-1`,`role collaborator`. `mock_server/server.js`. `profile`. `Olá, Ana`. `Em turno`.
- **all current data user-1.** shifts `collaboratorId`, attendance, notifications, preferences, swaps. no break. `userId` additive.
- `POST /auth/login`, `GET /me`, `GET /me/preferences`, `PATCH`, `GET /notifications`, `PATCH notifications/read`, `GET/POST/DELETE swaps`, `attendance`, `shifts`, `summary`, `confirm`, `DELETE`, `logout`, `forgot-password`.
- **Do not rename** `collaboratorId`, `collaboratorName`, `name`, `role`, `read`, `reminder`, `swapAlert`, `entry`,`break`,`exit`,`worked`, `title`,`subtitle`, `status`, `createdAt`, `unreadCount`. `Shift`. `Notification`. `Preference`. `Attendance`. `Swap`.
- **Do not replace** `PATCH notifications/read` with `read-all`; `PATCH me/preferences`; `DELETE swaps/{id}`; `POST auth/forgot-password`; `GET attendance/today`; `POST attendance/clock`; `GET shifts/summary`; `POST shifts/{id}/confirm`.
- `C3` `Nenhum colega disponível...`. `C4` sino. `A3` `activeTab=MainTabs.swaps`. `MainShell`.
- `Chrome` ordered demo. `npm start`. `flutter run`. `MockServer restart resets`. `login refazer`. `no push`.
- **Fase1 no change `server.js`, `lib`, tests.** **admin additive.** **Ana unaffected.** **No hidden changes.**
- **Riscos extras:** in-memory restart; no persistence; no concurrency; no audit; no real security; no RLS; no `admin` UI; no `role` enforcement currently; no `GET /me/userId` etc. no `read-all`. no `cancel` route. `PATCH` `Object.assign`. `notifications` current `read-all` naming confusion. `docs` stale. **Fase2 needed.**

---

## 9. Decisão proposta

**Propor contrato additive.** Não implementar Fase1. Fase2 só com aprovação. **No code, no tests, no MockServer, no FastAPI.** **No push.** **Chrome.** **Sem quebrar Ana.** **role server.** **403.** **userId.**

**PARE e aguarde aprovação antes da Fase 2.**
