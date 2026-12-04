# CUCO MockServer

Servidor HTTP local **`node:http`, sem dependências externas**, `cuco-mock-server 1.0.0`, `server.js`, `package.json`. `PORT=3000`, `DELAY_MS=300`, `PORT`,`DELAY_MS`. **No `npm install`, no lock, no persistence, in-memory reset, no production security, no real JWT signing, no `Slice B`, no contracts changed.** CORS `*`, `OPTIONS 204`, `Content-Type`, `Accept`, Bearer. `readJson` 1MB, `400 invalid_json`, `400 malformed`, `send`, `fail`, `forbidden`, `404`. `node --check`, `node --test`. `Shell.NotFoundError` `npm start` note use `node server.js`.

## Start
```sh
cd mock_server
npm start             # node server.js
# ou node server.js
$env:PORT=4000; $env:DELAY_MS=0; node server.js # PowerShell
```
Output `CUCO MockServer rodando em http://localhost:3000`, `Delay simulado`, health. App `--dart-define=API_BASE_URL=...`; `AppConfig`. `npm start --package-lock=false` only if requested; no package-lock here. `node server.js`. `npm test` **not defined**.

App base `http://localhost:3000/api/v1`, Android `http://10.0.2.2:3000/api/v1`, matching `PORT`. `GET http://localhost:3000/health`.

## Auth/users
`users`, `password cuco123`, `token`, `role`, `cargo`, `dadosDemonstracao`, `publicUser`, `currentUser`, `authorized`, `sessionUserId`, `_protected`, `_protectedAdmin`.
- `user-1 Ana Ribeiro ana@cuco.com.br collaborator Colaboradora mock-jwt-user-1`
- `user-2 Gabriel Silveira gabriel@cuco.com.br collaborator Colaborador mock-jwt-user-2`
- `user-3 Marcos Moraes marcos@cuco.com.br admin Administrador mock-jwt-user-3`
`POST /api/v1/auth/login`, Bearer `mock-jwt-user-N`; email lower; no token/password/cargo returned. `role` server. `manager` no. `user-3` no collaborator. `admin` no `user-3` collaborator.

## Endpoints actual
Base `/api/v1`, plus `GET /health`. `GET/POST/PATCH/DELETE`, `OPTIONS`.
### Public
`GET /health`; `POST /api/v1/auth/login`; `POST /api/v1/auth/forgot-password`.
### Protected
`POST /api/v1/auth/logout`; `GET /api/v1/me`; `GET/PATCH /api/v1/me/preferences`; `GET /api/v1/notifications`; `PATCH /api/v1/notifications/read`; `GET/POST /api/v1/swaps`; `DELETE /api/v1/swaps/:id`; `GET /api/v1/attendance/today`, `POST /api/v1/attendance/clock`; `GET /api/v1/shifts/summary`; `GET/POST /api/v1/shifts`; `GET/PATCH /api/v1/shifts/:id`; `POST /api/v1/shifts/:id/confirm`; `DELETE /api/v1/shifts/:id`; **admin** `GET /api/v1/admin/employees`, `GET /api/v1/admin/employees/:id`.
No `PUT`, no `/notifications/read-all`, no per-id notification read, no `PATCH /notifications/read/all`, no `POST /notifications/read-all`, no `PATCH /notifications/read-all`, no `GET /notifications/read-all`, no `POST /swaps/:id/cancel`, no swap accept/reject, no `POST /api/v1/swaps/:id/accept`, no `POST /api/v1/swaps/:id/reject`, no `GET /admin/dashboard`, no admin writes, no `/api/v1/users`, no `POST /auth/password-recovery`, no `PUT /me/preferences`, no `GET /me/preferences/{id}`, no `GET /me/userId`, no `Slice B`.

### Contracts `docs/03-api-contracts.md`
**Shift** `id,title,sector,date,startTime,endTime,status,collaboratorId,collaboratorName,notes,createdAt,userId,dadosDemonstracao`, status, own, `GET shifts`, `page/perPage/total/totalPages`, `status/from/to`, `summary total...`, `POST/PATCH`, `403`, `404`, `422`, `409`, `400`, `confirm`, `DELETE`. `PATCH` strips `id,userId,collaboratorId,collaboratorName,role,dadosDemonstracao`, no `422`, `collaboratorId` session.
**Preferences** `reminder,swapAlert`, merge, bool.
**Notifications** `items id,title,body,type,read,createdAt,userId,dadosDemonstracao`, `unreadCount`, `PATCH read`, no read-all.
**Swaps** `id,title,subtitle,status,createdAt,userId,dadosDemonstracao`, `awaiting/accepted/rejected`, `POST`, `DELETE`, no cancel.
**Attendance** `date,entry,break,exit,worked,location`, `entry/break/exit`, `time`, `worked`, `422`, no `location`.
**Admin** `AdminSummary`, `AdminEmployee`, `escalas/schedules`, `horasNoMes`, `ponto`, `trocas`, `_loadDashboard` app. no admin dashboard endpoint.
**Errors** `error.code/message/details/retryAfter`, `400`,`401`,`403`,`404`,`409`,`422`,`423`,`202`,`201`,`204`,`200`. `423 retryAfter 60`. `dadosDemonstracao`. `password` no. `publicUser`.

## Seed
No `npm seed`, seed in `server.js`.
Ana `shift-001..006`, `notice-1..3`, `swap-1/2`, attendance `user-1`, prefs.
Gabriel `shift-g01..g03`, `notice-g1/g2`, `swap-g1`, `user-2`, own sectors/horas, `Expedição`, not copy Ana, prefs.
Marcos `user-3`, prefs; `GET /me`, `/me/preferences`, `/notifications`, `/swaps`, `/attendance/today`, `/shifts`, profile `SettingsCard`, `notifications`; `PATCH` own; admin `GET admin`. `adminEmployee` ponto fallback, no admin attendance seed; `notifications` admin own; `dadosDemonstracao`. `failedAttempts`, `notifications`, `swaps`, `shifts`, `attendanceByUser`, `preferencesByUser`, reset.
No user4. `_id`,`_userId`,`_collaboratorId`,`_collaboratorName`,`_role`,`_dadosDemonstracao`,`_size`,`_raw`,`_`,`_match`,`_index`,`_i`,`_id`,`_userId`,`_collaboratorId`,`_collaboratorName`,`_role`,`_dadosDemonstracao`.

## Isolation
`sessionUserId`; own `userId/collaboratorId`; `403`; `404`; no `Carlos`,`Julia`; `admin` `user-3` no employee; admin `forbidden`; no `PATCH` admin. `notification` own; `swap` own; `shift` own; `preferences` own; `attendance` own. `role` not body. no `Slice B`.

## Test
```sh
node --check server.js
node --test
```
`node:test`, real server `PORT=0`, `DELAY_MS=0`, `fetch`, `admin_mvp_red`, `swap_seed`, no `npm`. `npm start`. no secrets. `docs/TESTE-MANUAL.md`. no server changes for docs.

## `docs/03`
Full. no `read-all`. root `CONTRIBUTING`.
