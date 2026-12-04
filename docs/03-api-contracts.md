# 03 — Contratos da API CUCO (MockServer real)

**Base URL** `http://localhost:3000/api/v1` web/desktop/iOS; `http://10.0.2.2:3000/api/v1` Android emulador; `PORT` server; `--dart-define=API_BASE_URL=...`. `AppConfig.baseUrl`, `AppConfig.requestTimeout=10s`, `Content-Type/Accept application/json`, `Authorization: Bearer <token>`, CORS `*`, `OPTIONS 204`, `jsonEncode`, `_publicAuthPaths`. **Nenhum contrato alterado; não inventar endpoints; não há `read-all`, `PATCH /admin`, `Slice B`, `/api/v1/users`, `/me/userId`, `PUT /me/preferences`, `POST /notifications/{id}/read`, `POST /swaps/{id}/cancel`, `POST /swaps/{id}/accept`, `POST /swaps/{id}/reject`, `POST /auth/password-recovery`, `GET /notifications/read-all`, `GET /admin/dashboard`, `POST /admin/employees`, `PATCH /admin/employees`, `DELETE /admin/employees`, `POST/PATCH/DELETE /admin/shifts`.**

MockServer `node:http` no deps in-memory, `PORT=3000`, `DELAY_MS=300`, `readJson` max1MB, `400 invalid_json`, `send`, `fail`, `publicUser`, `currentUser`, `authorized`, `forbidden`, `_public...`. `mock_server/README.md`, `docs/PADROES`, `docs/04`. `docs/propostas/ADMIN-MVP-CONTRATO` historical. `docs/03` actual. `docs/03` `http` local no prod.

## Common
- Requests with body `Content-Type application/json`, app `ApiClient` also `Accept`, `jsonEncode`, `Uri`, `query`, `GET/POST/PATCH/DELETE`, no `PUT`. Body empty → `{}` server; app no body `''`.
- **Public** `GET /health`, `POST /api/v1/auth/login`, `POST /api/v1/auth/forgot-password`. Everything `/api/v1/` protected `currentUser` Bearer; `401 unauthorized`. `POST /api/v1/auth/logout` requires auth in MockServer (`docs` old `except login and health` insufficient; `ApiClient._publicAuthPaths` only `/auth/login`,`/auth/forgot-password`, app logout has token).
- `401` triggers `ApiClient.onUnauthorized` except `_publicAuthPaths`; `_protected`; `SessionManager.clear`; `kSessionExpiredMessage`; **not on login/forgot**. `403 forbidden` admin + `forbidden` shifts/swaps; `404 not_found`; `422 validation_error` + `details`; `423 too_many_attempts` + `error.retryAfter=60`; `400 invalid_json`; `network_error` app; no retry `ApiClient`. `ApiException.fromResponse`.
- `role` server `collaborator`/`admin`; `_protectedAdmin` role admin; `manager` not admin; no `Slice B`; `sessionUserId`; `userId`/`collaboratorId` body ignored where noted; `publicUser` no `cargo`,`token`,`password`,`dadosDemonstracao`. `dadosDemonstracao`.
- Mock returns `dadosDemonstracao:true` extra fields; app ignores unknown. `name/nome`, `schedules/escalas`, `dataDemonstracao/dadosDemonstracao`, `json` fallbacks app. Server `user` public no `cargo`.

## 1. Health
`GET /health` public. `200 {"status":"ok","service":"cuco-mock-server","version":"1.0.0"}`. no `/api/v1/health`.

## 2. Auth
### `POST /api/v1/auth/login` public
Request `email`,`password`. Email lowercased server; regex; `password.length>=6`; actual `cuco123`; `422` if invalid (not `400`); `401 invalid_credentials` generic; `423 too_many_attempts` after 5 failed same email in 60s, `retryAfter:60`; success resets; `failedAttempts`. `password` not returned.
Response 200 `{"token":"mock-jwt-user-1","tokenType":"Bearer","expiresIn":3600,"user":{"id":"user-1","name":"Ana Ribeiro","email":"ana@cuco.com.br","role":"collaborator"}}`. `AuthResponse`, `User`.
### `POST /api/v1/auth/forgot-password` public
`email` regex; `422 validation_error details:["email"]`; **always `202 {"message":"Se houver uma conta para este e-mail, enviamos um link."}`** no existence; no email real.
### `POST /api/v1/auth/logout` protected
`204`. no body. **local `SessionManager.clear`, admin `goToLogin`, `DefaultProfileCoordinator`, `DefaultHomeCoordinator.goToLogin`, profile navigates even server fails; MockServer doesn't invalidate token server-side.**
### `GET /api/v1/me` protected
`200 publicUser` `id/name/email/role`. `401`.

## 3. Shifts
`Shift` `id,title,sector,date(YYYY-MM-DD),startTime(HH:mm),endTime(HH:mm),status,collaboratorId,collaboratorName,notes,createdAt`. `notes null`. status `confirmed`,`pending`,`cancelled`; `ShiftStatus.fromJson` unknown→`cancelled`; label `Confirmada/Pendente/Cancelada`. `userId` extra server; app uses `collaboratorId`. No `role`. Own data `userId==sessionUserId || collaboratorId==sessionUserId`. `ShiftPage`, `ShiftSummary`. `ShiftService`.

### `GET /api/v1/shifts` protected
Query `status` optional `all` default no filter, `confirmed`,`pending`,`cancelled`, unknown filters no match; `from`,`to` `YYYY-MM-DD` inclusive; `page` int min1 default1; `perPage` int min1 max50 default20. **App `HttpShiftService` sends only `page`,`perPage`,`status`, not `from/to`, app no `all`.** `ShiftService.listShifts`. `items`, `page`,`perPage`,`total`,`totalPages`, `items:[]`. own.
Example `id shift-001 title Recepção — Turno da manhã sector Recepção date... startTime08:00 endTime16:00 status confirmed collaboratorId user-1 collaboratorName Ana Ribeiro notes Levar crachá. createdAt...`.
### `GET /api/v1/shifts/summary` protected
`total`,`confirmed`,`pending`,`cancelled`,`totalHours`,`weekHours` + `dadosDemonstracao`. own. `totalHours` all owned incl cancelled in Mock; `weekHours` today→+7 not cancelled filter in `summary` (actual `isThisWeek`, no cancelled filter) — **don't invent**; `hoursThisMonth` admin excludes cancelled. `ShiftSummary`. `GET summary route order before :id`. `weekHours`.
### `GET /api/v1/shifts/:id` protected
`200 Shift`, `404 not_found`, `403 forbidden`. own.
### `POST /api/v1/shifts` protected
Required `title`,`sector`,`date`,`startTime`,`endTime`, non-empty string; missing `422 details`. Optional `notes`, `status` server `confirmed`→confirmed else `pending`; **app `HttpShiftService.create` sends only title/sector/date/startTime/endTime/notes, no `status`**. `201`. `id shift-NNN` `newId`, `collaboratorId/userId/collaboratorName session`, `dadosDemonstracao`, `createdAt`. `422`, `400`, `401`.
### `PATCH /api/v1/shifts/:id` protected
Partial, `200`, `404`,`403`,`400`, **no `422`**; merge; strip `id`,`userId`,`collaboratorId`,`collaboratorName`,`role`,`dadosDemonstracao`; force `id`, `userId`,`collaboratorId` session, `collaboratorName` existing, `dadosDemonstracao`; no extra whitelist for `title` etc. app `ShiftService.update`. **No admin shift update.**
### `POST /api/v1/shifts/:id/confirm` protected
No body; own; `404`; `409 invalid_state` if not `pending`; `200 status confirmed`. app `ShiftDetailViewModel.confirm`. `POST`, not `PATCH`.
### `DELETE /api/v1/shifts/:id` protected
own; `404`; `204`. app `ShiftService.remove`. no UI. no admin.
`ShiftService.create/update/confirm/remove` `HttpShiftService`; UI currently confirm + swap + ponto, no create/edit/delete UI. `ShiftDetail`. no `48h`.

## 4. Notifications
`GET /api/v1/notifications` protected. `items` own `id,title,body,type,read` + `createdAt,userId,dadosDemonstracao`, `unreadCount`, `type shift/swap/attendance`. `NoticeData` `unread=json['read']==false`. `unreadCount` fallback app raw.length. `200`.
`PATCH /api/v1/notifications/read` protected no body; marks all own `read=true`; `{"unreadCount":0,dadosDemonstracao:true}`; `NotificationService.markAllRead`; `notificationRevision`; `Marcar lidas`. **No `PATCH /notifications/read/all`, no `/read-all`, no per-id read, no `POST`.** `notificationRevision`, `swapRevision`.

## 5. Swaps
`SwapData id,title,subtitle,status,createdAt,userId,dadosDemonstracao`. status `awaiting`,`accepted`,`rejected` (+`SwapStatus` DS awaiting/approved/rejected; `AdminSwapStatus.visual`).
`GET /api/v1/swaps` own `{"items":[...],dadosDemonstracao}`. `POST` `title`,`subtitle` non-empty; `201 awaiting`, `422 details title/subtitle`, `id swap-Date.now`, own; `DELETE /api/v1/swaps/:id` own `204`,`404`,`403`. **No accept/reject, no `POST /cancel`, no admin cancel.** collaborator `onCancel` own `awaiting`; `SwapService`. `AdminSwapsView` read-only. `notification`, `swapRevision`.

## 6. Attendance / Ponto
`GET /api/v1/attendance/today` own; `AttendanceData date,entry,break→breakTime,exit,worked,location`; `null`; `worked` `HHhMM` server; fallback location `Recepção`; `userId,dadosDemonstracao`. `POST /api/v1/attendance/clock` `action` `entry`,`break`,`exit`, optional `time HH:mm`, else server current; `422 details:["action"]`, `400`, `200`, `attendanceByUser`. `entry`,`break`,`exit`,`worked`, no `location` update, no attendance GET admin write. `AttendanceService`.

## 7. Preferences
`GET /api/v1/me/preferences` own `{"reminder":true,"swapAlert":true,userId,dadosDemonstracao}` `preferencesFor`; `PATCH` merge `reminder`,`swapAlert`, booleans `422`, `400`, `200`, `PreferencesData`, `PreferenceService`, `SettingsCard`, collaborator `ProfileViewModel`, admin `AdminProfileView`. no `PUT`, no `/preferences/{id}`.

## 8. Administração
`role admin` `_protectedAdmin`, server `session.role!=='admin'` **403 forbidden**.
`GET /api/v1/admin/employees` admin `200 {"items":[AdminSummary...],"total":n,dadosDemonstracao}` **only `role collaborator`, no user-3**, no `user-1/2` hardcoded, `adminSummary`. `403`,`401`. app filters `role collaborator` again `AdminEmployeesViewModel`.
`GET /api/v1/admin/employees/:id` admin `200 AdminEmployee`, `404 not_found`, `403`. `AdminEmployee` `id,name,nome,email,role,cargo,dadosDemonstracao,escalas,schedules,horasNoMes,ponto,trocas`. `escalas/schedules` all owned not only current month; `horasNoMes` current month non-cancelled; `hoursOf` overnight; `ponto` `AttendanceData` fallback; `trocas` own `SwapData`; `adminEmployee`. `Shift`. **No `GET /admin/dashboard`, no admin write, no `PATCH/POST/DELETE`, no `Slice B`.**

`AdminDashboardSummary` app `employees,confirmedShifts,hoursInMonth,swaps`. `AdminEmployeesViewModel._loadDashboard` calls `GET /admin/employees` + `GET /admin/employees/{id}` for each collaborator, `role`, `horasNoMes`, `confirmed` name `confirmed`, `_employeeDetails`, `_swaps`, `_dashboardPartial`, `_dashboardLoading`, `notifyListeners`, `_select`. Home `AdminDashboard`, `_AdminSummaryHero`, `_AdminQuickActions`, `_AdminStatStrip`, `Próximas escalas da equipe`, `ShiftTimelineTile`, `take(3)`, `upcomingShifts`, `ShiftPresentation.toViewData`, `ShiftViewData`, `ShiftStatus`, `ShiftFormatter`, no `/admin/dashboard`, no invented. Admin `Notifications` uses `GET/PATCH notifications`; admin `PreferenceService` `/me/preferences`. `AdminArea`. `_protectedAdmin`.

## Status matrix actual
- `GET /health`, `GET /me`, `GET/PATCH me/preferences`, `GET notifications`, `PATCH notifications/read`, `GET/POST swaps`, `DELETE swaps`, `GET/POST attendance`, `GET summary`, `GET shifts`, `GET/POST shifts`, `GET/PATCH shifts`, `POST confirm`, `DELETE shifts`, `GET admin/employees`, `GET admin/employees/:id`, `POST logout`, `POST login`, `POST forgot`, `OPTIONS`.
- `201 POST shifts`, `POST swaps`; `202 forgot`; `204 logout`, `DELETE`, `OPTIONS`; `200`; `400 invalid_json`; `401`; `403`; `404`; `409 invalid_state`; `422`; `423`. `PATCH shifts` no `422`, `PATCH preferences` `422`, `POST swaps` `422`, `POST attendance` `422`, `POST login` `422/423`, `POST forgot` `422`. no `405` explicit; unmatched `404`.
`GET /notifications/read` no. `PATCH notifications/read` no per id. `GET/POST /notifications/read-all` no. `PATCH /notifications/read-all` no. `GET /notifications/read` no. `PUT /me/preferences` no. `POST /me/preferences` no. `POST /shifts/:id/cancel` no. `POST /swaps/:id/cancel` no. `GET /admin/dashboard` no. `GET /users` no. `POST /admin/...` no. `PATCH /admin/...` no. `DELETE /admin/...` no. no `PUT`. no `Slice B`.

## Testing real
`node --test mock_server/test`; `node server.js`; `PORT=0`,`DELAY_MS=0`; real HTTP tests; `mock_server/test/admin_mvp_red`, `swap_seed...`; `mock_server/README.md`. app `fakes` tests. `curl`. `mock-jwt-user-3` admin. no contract changes. no package lock.
