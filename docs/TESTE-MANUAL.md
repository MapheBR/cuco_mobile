# Teste manual — CUCO

> **Procedimento atual:** `Roteiro de demo Chrome` + comandos `README`/`CONTRIBUTING` + `docs/03-api-contracts.md`. **`cuco123`, `mock-jwt-user-*`, `MockServer` in-memory; sem FastAPI/endpoint novo.** `/admin` `AdminArea`, `_protectedAdmin`, `AdminDashboard`, `AppButton`, `showCucoSignOutSheet`, `PATCH /notifications/read`, `PATCH /me/preferences`, `POST /api/v1/attendance/clock`, `PATCH /api/v1/notifications/read`, `POST /api/v1/auth/forgot-password`, `DELETE /api/v1/swaps/:id`, `POST /api/v1/auth/login`, `POST /api/v1/auth/logout`. **Sem `read-all`, `POST /cancel`, `password-recovery`, `requestReset`, `Object.assign`, `PUT`, `PATCH /admin`.**
>
> **Registros históricos:** seções `Ensaio final`, `Regressão pós-MVP admin`, `Fase 5.2`, logs `OK` datados, contagens `117/124/16`, `Fase`, `Slice`, `Skill` etc preservadas como histórico; **não são gate atual**. Estado atual `README`, `docs/04`, `docs/03`, `docs/PADROES`, `docs/DESIGN-SYSTEM.md`, `mock_server/README`, `CONTRIBUTING`.

**Executado em:** 02/12/2026 — Fase 5 (fechamento para apresentação) · **Ambiente:** Windows 10 Home, Flutter 3.47.3 / Dart 3.13.3, Chrome 158, MockServer Node puro na porta 3000.

**Demo alvo:** Chrome. **A3:** aplicado (`Detalhe → Trocar` e `Home → Trocar` selecionam a aba `Trocas`, sem empilhar outro `MainShell`). **Push:** não realizado.

> OK só é usado quando o passo foi **executado nesta fase** e observado aqui. A persistência com Chrome fechado por completo tem evidência manual da Fase 4.1 e reverificação automatizada na Fase 5 (`session_bootstrap_test` + `session_storage_test`). Não testado: emulador Android/iOS (nenhum dispositivo conectado). Android/iOS é **melhoria (fora da demo Chrome)**, não bloqueio.

## Preparação

```sh
cd mock_server && npm start
```

```sh
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:3000/api/v1
```

Evidência desta fase foi registrada no **Chrome**; o harness serviu o app em `http://localhost:8080` (`flutter run -d web-server --web-port=8080 --dart-define=API_BASE_URL=http://localhost:3000/api/v1` + Chrome) e o MockServer em `http://localhost:3000`.

Credenciais: `ana@cuco.com.br` / `cuco123`.

---

## Roteiro de demo Chrome (ordem fixa)

1. **Reiniciar MockServer:** encerrar `node server.js`, `cd mock_server && npm start`; `GET http://localhost:3000/health` → `{"status":"ok","service":"cuco-mock-server","version":"1.0.0"}`. MockServer é o backend oficial do protótipo; **não integrar FastAPI**.
2. **Login:** abrir `#/login`, `ana@cuco.com.br` / `cuco123`, **Entrar** → `#/main`, `Olá, Ana`. (Neste ambiente Flutter web, se o campo de senha não registrar na primeira tentativa, preencher novamente e tocar em Entrar.)
3. **Home (Registrar saída):** `Em turno` + `Registrar saída` → POST `/api/v1/attendance/clock` `action:'exit'`, toast `Saída registrada às HH:mm.`, hero volta a `Próximo turno`, permanece em `#/main`.
4. **Escalas com filtro:** tab **Escalas** → `#/main` shell, `Minhas escalas`, chip **Confirmadas** → só escalas `Confirmada`, chip `Confirmadas` marcado.
5. **Trocas (sheet):** tab **Trocas** → FAB **Solicitar troca** → sheet `Solicitar troca`, `Escolha quem pode cobrir seu turno.`, `Nenhum colega disponível para cobrir seu turno.`, `Enviar solicitação` **desabilitado**; nenhum candidato fictício.
6. **Notificações (marcar lidas, conferir sino):** dispensar sheet; **sino** `Notificações, N não lidas` → **Marcar lidas** → `Marcar lidas` desabilitado; voltar → sino `Notificações, 0 não lidas`.
7. **Perfil:** tab **Perfil** → `Ana Ribeiro`, `ana@cuco.com.br`, `Colaborador`, `Lembrar escala na véspera`, `Aviso de troca recebida`. (Pode alternar `Lembrar escala na véspera`.)
8. **Logout:** **Sair da conta** → `#/login`. `DefaultProfileCoordinator.goToLogin` (`ProfileCoordinator.goToLogin`) faz `pushNamedAndRemoveUntil('/login', (_) => false)`. `401` em rota autenticada também limpa sessão e volta ao login com `kSessionExpiredMessage`.

### Atalhos que NÃO devem ser usados nesta demo

- **Não** navegar manualmente para `#/swaps`, `#/main`, `#/home`, `#/shifts`, `#/profile`, `#/shift-detail`, `#/attendance`, `#/notifications`, `#/calendar`, `#/forgot-password` no meio da apresentação. As rotas `/main`, `/home`, `/shifts`, `/swaps`, `/profile` constroem **outro `MainShell`** se empurradas; `/attendance`, `/notifications`, `/calendar`, `/shift-detail`, `/forgot-password` são telas empurradas fora das quatro abas.
- **Não** usar atalho **Ponto** da Home no roteiro ordenado; usar **Registrar saída** (item 3).
- **Não** usar atalho **Calendário** da Home no roteiro ordenado; usar tab **Escalas** (item 4).
- **Não** usar `/notifications` direto; usar o **sino** (item 6).
- **Não** usar `/attendance` direto; usar **Registrar saída** (item 3).
- **Não** usar `pushNamed('/swaps')`; após A3, `DefaultShiftDetailCoordinator.openSwap()` faz `activeTab.value = MainTabs.swaps`.
- **Restante após A3:** não há atalho de app restante que empilhe `/swaps`. `DefaultShiftDetailCoordinator.openAttendance()` ainda faz `pushNamed('/attendance')` para a tela **Ponto** (não é `MainShell` e não é usado nesta ordem); `HomeCoordinator.openCalendar/openNotifications/openAttendance` empilham `/calendar`,`/notifications`,`/attendance` (não duplicam `MainShell`); nenhum `pushNamed('/swaps')` resta.

---

## 1. Login

- **Passo executado:** abrir `#/login`, preencher `ana@cuco.com.br` / `cuco123`, tocar em **Entrar**.
- **Esperado:** navegar para `/main`.
- **Observado:** `http://localhost:8080/#/main`, `Olá, Ana`, `quarta, 2 de dezembro`, `Em turno`, sino `Notificações, 2 não lidas`. `POST /api/v1/auth/login` no MockServer → `{"token":"mock-jwt-user-1","tokenType":"Bearer","expiresIn":3600,"user":{"id":"user-1","name":"Ana Ribeiro","email":"ana@cuco.com.br","role":"collaborator"}}`.
- **Resultado:** **OK**

## 2. Persistência — Chrome fechado por completo

- **Passo executado:** com sessão ativa, fechar **todas** as abas do Chrome e encerrar processos `chrome.exe`, abrir nova aba em `http://localhost:8080/#/main`. (Manual completo executado na Fase 4.1; na Fase 5 reverificado automaticamente em `test/core/session_bootstrap_test.dart` + `test/services/session_storage_test.dart`, `All tests passed!`.)
- **Esperado:** abrir direto na Home, sem splash e sem login.
- **Observado:** nova aba abriu em `#/main` com `Olá, Ana`, sino, hero e escalas — nenhum formulário de login. `SessionBootstrap.restore()` valida token em `/me`; `401` limpa storage; falha de rede não apaga token; token válido restaura `appSession`.
- **Onde o token é armazenado:** `SecureSessionStorage(const FlutterSecureStorage())`, `SessionManager.storage`; **`shared_preferences` guarda apenas o último e-mail** (`SharedPreferencesStorage.lastEmailKey`); nenhum token em logs; `SessionBootstrap` `GET /me`; `SessionManager.clear`. Não afirmar `window.localStorage`/cifra de localStorage específica sem verificar versão/plataforma `flutter_secure_storage`.
- **Resultado:** **OK** (manual completo na Fase 4.1; automatizado na Fase 5)

## 3. Recuperar senha / "Link enviado"

- **Passo executado:** logout → **Esqueci minha senha** → `ana@cuco.com.br` → **Enviar link**.
- **Esperado:** mensagem neutra e tela própria com reenvio regressivo.
- **Observado:** `Verifique seu e-mail`, `Se houver uma conta para ana@cuco.com.br, o link chega em alguns minutos.`, `Reenviar em 0:45` desabilitado, `Reenviar link`, `Voltar ao login`. Título `Recuperar senha` **uma única vez**. `PasswordRecoveryService.request` chama `POST /api/v1/auth/forgot-password`, resposta neutra 202; `LinkSentView`, `resendIn=45`, `mark_email_read_outlined`, `OutlinedButton`, `AppButton`, não há `requestReset`, `password-recovery`, `auth/password-recovery`, envio e-mail real.
- **Resultado:** **OK**

## 4. Home

- **Passo executado:** observar a Home após login.
- **Esperado:** saudação, hero, atalhos, métricas, timeline e barra inferior fixa.
- **Observado:** `Olá, Ana`, `quarta, 2 de dezembro`, hero `Próximo turno`/`Em turno`, atalhos `Trocar`/`Calendário`/`Ponto`, barra `Início`,`Escalas`,`Trocas`,`Perfil`, `Em turno Registrar saída`, `GET /api/v1/shifts`, `GET /api/v1/shifts/summary`, `GET /api/v1/notifications`, `GET /api/v1/attendance/today`. `IndexedStack` mantém as quatro abas criadas uma vez; trocar aba só muda índice.
- **Resultado:** **OK**

## 5. Registrar saída na Home

- **Passo executado:** com `Em turno` visível, tocar em **Registrar saída**.
- **Esperado:** POST ao MockServer, toast e hero voltando a `Próximo turno`.
- **Observado:** `Saída registrada às 09:41.` / `Saída registrada`; `Em turno` removido; `Próximo turno`; permanece em `#/main`. `AttendanceService.clock('exit')` envia `POST /api/v1/attendance/clock` `action:'exit'`; servidor usa `time` ou hora atual; `worked`; não há `AttendanceService.record`, `check_out`, `clockSkew`, `serverTime`.
- **Resultado:** **OK**

## 6. Escalas com filtro

- **Passo executado:** tab **Escalas** → **Confirmadas**.
- **Esperado:** apenas escalas confirmadas.
- **Observado:** `Minhas escalas`, chips `Todas`,`Confirmadas`,`Pendentes`,`Canceladas`; `Confirmadas` `checked=true`; lista filtrada `Confirmada`. `ShiftsViewModel.setFilter(ShiftStatus.confirmed)` → `GET /api/v1/shifts?status=confirmed`; filtro local `matchesShiftStatus` reaplicado localmente se a API falhar; `ShiftStatus.fromJson` desconhecido → `cancelled`.
- **Resultado:** **OK**

## 7. Trocas / solicitar troca

- **Passo executado:** tab **Trocas** → FAB **Solicitar troca**. Caminho **Detalhe da escala → Trocar** também verificado (A3).
- **Esperado:** nenhum candidato fictício como disponível.
- **Observado:** sheet `Solicitar troca`, `Escolha quem pode cobrir seu turno.`, `Nenhum colega disponível para cobrir seu turno.`, `Enviar solicitação` desabilitado. Nenhum nome de colega como candidato. `SwapRequestSheet` recebe `candidates` vazio; **C3** resolvido sem endpoint novo. `DefaultShiftDetailCoordinator.openSwap()` → `activeTab.value = MainTabs.swaps`, `canPop` permanece `false`, um único `MainShell`. `SwapService.create` `POST /api/v1/swaps`, `cancel` `DELETE /api/v1/swaps/:id`, `204`; **no `POST /cancel`**, no `requestedBy`; cancelar troca **não** desfaz `status` da escala; `GET /api/v1/swaps` own `userId`,`title`,`subtitle`,`status`,`createdAt`,`dadosDemonstracao`.
- **Resultado:** **OK**

## 8. Notificações

- **Passo executado:** sino na Home → **Marcar lidas** → conferir sino.
- **Esperado:** indicadores removidos.
- **Observado:** `Notificações, 2 não lidas` → `Marcar lidas` → `Marcar lidas` desabilitado → `Notificações, 0 não lidas`. `NotificationService.markAllRead` `PATCH /api/v1/notifications/read`; `C4` `notificationRevision` invalida Home e `swapRevision` invalida Trocas; não há `read-all` nem `POST /api/v1/notifications/{id}/read`.
- **Resultado:** **OK**

## 9. Perfil e logout

- **Passo executado:** tab **Perfil** → alternar `Lembrar escala na véspera` → **Sair da conta** → confirmar **Sair**.
- **Esperado:** switch muda; logout retorna ao login.
- **Observado:** `Ana Ribeiro`, `ana@cuco.com.br`, `Colaborador`, `Lembrar escala na véspera` `checked=true→false`, `Aviso de troca recebida` `checked=true`; `Sair da conta` + `Sair` → `#/login`. `PreferenceService` `GET /api/v1/me/preferences` + `PATCH /api/v1/me/preferences`. `ProfileViewModel.signOut` chama `POST /api/v1/auth/logout`, limpa sessão/storage e navega ao login mesmo se servidor falhar.
- **Resultado:** **OK**

## Resumo

| # | Fluxo | Resultado |
|---|---|---|
| 1 | Login | OK |
| 2 | Persistência com Chrome fechado | OK (manual Fase 4.1 + automatizado Fase 5) |
| 3 | Recuperar senha / Link enviado | OK |
| 4 | Home | OK |
| 5 | Registrar saída | OK |
| 6 | Escalas com filtro | OK |
| 7 | Trocas / sheet | OK |
| 8 | Notificações | OK |
| 9 | Perfil e logout | OK |

**Falhas funcionais:** nenhuma. **A3 removido da ressalva:** `Detalhe da escala → Trocar` não empilha outro `MainShell`; `pushNamed('/swaps')` substituído por `activeTab.value = MainTabs.swaps`. **C3:** sheet sem candidatos fictícios; texto exato `Nenhum colega disponível para cobrir seu turno.`. **A1:** Implementado, não testado — melhoria (fora da demo Chrome). **Não testado:** emulador Android/iOS (nenhum dispositivo conectado). **Push:** não realizado.

---

## Ensaio final

**Data e hora do ensaio:** 2026-12-02 12:09:58 -03:00 (data/hora atual do sistema no início do registro; ensaio manual da demo Chrome aprovado). **Fase 6:** registro final, sem alteração de código, testes ou contratos. **Demo:** Chrome. **Push:** não. **Não altera nenhum outro arquivo.**

**MockServer reiniciado antes do ensaio:** sim. MockServer foi reiniciado antes do ensaio; `GET http://localhost:3000/health` respondeu `{"status":"ok","service":"cuco-mock-server","version":"1.0.0"}`. MockServer em memória reinicia dados; backend oficial; não integrar FastAPI.

**Comandos exatos usados (registrados para reprodução):**

```sh
cd mock_server
npm start
```

```sh
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:3000/api/v1
```

**Nota de login de senha:** o login de senha pode precisar ser refeito, se ocorrer. Neste ambiente Flutter web, se o campo de senha não registrar na primeira tentativa (`Informe sua senha.`), preencher a senha novamente e tocar em **Entrar**; `ana@cuco.com.br` / `cuco123`.

**Ordem fixa executada:** reiniciar MockServer → login → Home (Registrar saída) → Escalas com filtro → Trocas (sheet) → Notificações (marcar lidas, conferir sino) → Perfil → logout.

### Resultado de cada um dos 8 passos

| # | Passo | Resultado | O que foi observado |
|---|---|---|---|
| 1 | Reiniciar MockServer | **OK** | MockServer reiniciado; `node server.js` encerrado; `npm start` em `mock_server`; `GET /health` → `{"status":"ok","service":"cuco-mock-server","version":"1.0.0"}`; base `http://localhost:3000/api/v1`. |
| 2 | Login | **OK** | Chrome; `#/login`; `ana@cuco.com.br` / `cuco123`; **Entrar**; `#/main`; `Olá, Ana`; `Em turno`. Se senha não registrar, refazer login de senha (preencher senha novamente + Entrar). |
| 3 | Home (Registrar saída) | **OK** | `Em turno` + **Registrar saída**; `POST /api/v1/attendance/clock` `action:'exit'`; toast `Saída registrada` / `Saída registrada às 09:41.`; `Em turno` removido; `Próximo turno`; permanece `#/main`. |
| 4 | Escalas com filtro | **OK** | tab **Escalas**; `Minhas escalas`; `Todas`,`Confirmadas`,`Pendentes`,`Canceladas`; **Confirmadas**; `checked=true`; `GET /api/v1/shifts?status=confirmed`; só `Confirmada`. |
| 5 | Trocas (sheet) | **OK** | tab **Trocas**; FAB **Solicitar troca**; `Solicitar troca`; `Escolha quem pode cobrir seu turno.`; `Nenhum colega disponível para cobrir seu turno.`; `Enviar solicitação` desabilitado; nenhum candidato fictício; `candidates` vazio; `activeTab=MainTabs.swaps`; um `MainShell`. |
| 6 | Notificações (marcar lidas, conferir sino) | **OK** | dispensar sheet; sino `Notificações, 2 não lidas`; **Marcar lidas**; `PATCH /api/v1/notifications/read`; `Marcar lidas` desabilitado; voltar; `Notificações, 0 não lidas`. |
| 7 | Perfil | **OK** | tab **Perfil**; `Ana Ribeiro`; `ana@cuco.com.br`; `Colaborador`; `Lembrar escala na véspera` `checked=true`; `Aviso de troca recebida` `checked=true`; pode alternar `Lembrar escala na véspera` `checked=true→false`. |
| 8 | Logout | **OK** | **Sair da conta**; `Sair da conta?`; **Sair**; `#/login`; `DefaultProfileCoordinator.goToLogin` `pushNamedAndRemoveUntil('/login', (_) => false)`; sessão/storage limpos. |

**Falhas funcionais no ensaio final:** nenhuma. **OK só com observação registrada.** **Ressalva:** `flutter test integration_test -d chrome` não é suportado para integration test nesta versão; integration test verde com `flutter-tester`. **A1** melhoria fora da demo Chrome. **Push:** não.

---

## Regressão pós-MVP admin

**Fase 3.1. Data/hora:** 2026-12-02 14:13:16 -03:00. **Demo:** Chrome. **Conta:** `ana@cuco.com.br` / `cuco123`. **Nenhuma alteração de código no app, nenhuma alteração no MockServer; só este registro.** **Sem push.**

**MockServer reiniciado antes:** sim. `cd mock_server && npm start`. `GET http://localhost:3000/health` → `{"status":"ok","service":"cuco-mock-server","version":"1.0.0"}`. Estado em memória reiniciado. MockServer reiniciado novamente **antes do ensaio de 8 passos**. Comando `flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:3000/api/v1`. Chrome real; nesta execução `flutter run -d chrome` abriu `http://localhost:62881`, e o ensaio usou `#/login`→`#/main`.
**Login de senha pode precisar ser refeito, se ocorrer:** neste ambiente Flutter web, se `_password` não registrar (`Informe sua senha.`), preencher senha novamente + **Entrar**; não é falha app.

### Verificação automatizada

- `flutter test` app: `EXIT=0`, **117/117 All tests passed!**
- `flutter test integration_test -d flutter-tester --dart-define=API_BASE_URL=http://localhost:3000/api/v1`: `EXIT=0`, **1/1 All tests passed!** `login -> home -> registrar ponto`, `Saída registrada`.
- `cd mock_server && node --test`: `EXIT=0`, **16/16**; no app change.
- `POST /api/v1/auth/login` `ana@cuco.com.br/cuco123` → `mock-jwt-user-1`, `user-1`.
- **Ana só próprios:** `GET /api/v1/shifts?perPage=50` token `mock-jwt-user-1` → `shiftCount=6`, ids `shift-001,shift-002,shift-003,shift-004,shift-005,shift-006`, `userId=user-1`,`collaboratorId=user-1`, `noUser2InShifts=true`. `GET /api/v1/notifications` → `notice-1`,`notice-2`,`notice-3`, `unreadCount=0` (após **Marcar lidas**), `noUser2InNotifications=true`. No `user-2`/`Gabriel` in own data. `user-1` only.

### Ordem fixa + 8 passos observados

1. **Reiniciar MockServer** — **OK.** kill/restart `npm start`; `GET /health` `status ok`,`cuco-mock-server`,`1.0.0`; base `http://localhost:3000/api/v1`.
2. **Login** — **OK.** Chrome `#/login`, `ana@cuco.com.br/cuco123`, **Entrar**; `#/main`; `Olá, Ana`, `quarta, 2 de dezembro`, `Em turno`, sino `Notificações, 2 não lidas`; `mock-jwt-user-1`. Senha re-faz se não registrar.
3. **Home (Registrar saída)** — **OK.** `Em turno` + **Registrar saída**; toast `Saída registrada`; `Em turno` removido; `Próximo turno`; `#/main`. `POST /api/v1/attendance/clock` `action:'exit'`.
4. **Escalas com filtro** — **OK.** tab **Escalas**; `Minhas escalas`; `Todas`,`Confirmadas`,`Pendentes`,`Canceladas`; **Confirmadas** `checked=true`; outros `checked=false`; filtered list `Confirmada`; `GET /api/v1/shifts?status=confirmed`.
5. **Trocas (sheet)** — **OK.** tab **Trocas**; FAB **Solicitar troca**; sheet `Solicitar troca`,`Escolha quem pode cobrir seu turno.`,`Nenhum colega disponível para cobrir seu turno.`,`Enviar solicitação disabled=true`; nenhum candidato fictício. dispensar sheet.
6. **Notificações (marcar lidas, conferir sino)** — **OK.** **Início**; sino `Notificações, 2 não lidas`; **Marcar lidas**; `Marcar lidas disabled=true`; `PATCH /api/v1/notifications/read`; voltar; sino `Notificações, 0 não lidas`. `notice-1..3`. `unreadCount 2→0`.
7. **Perfil** — **OK.** tab **Perfil**; `Ana Ribeiro`,`ana@cuco.com.br`,`Colaborador`,`Lembrar escala na véspera`,`Aviso de troca recebida`; `Sair da conta`.
8. **Logout** — **OK.** **Sair da conta** + **Sair**; `#/login`. sessão/storage limpos.

**Falhas funcionais:** nenhuma. **OK só com observação.**
**Regressão app pós-MVP admin:** `flutter test` 117/117; `integration_test` 1/1; `node --test` 16/16; no app code; no MockServer code; no push.
**Skills:** `verification-loop` ECC `C:\Users\Suporte Tecnova\Desktop\VORNIA\node_modules\ecc-universal\skills\verification-loop\SKILL.md`. `testing-session` (SweetClaude) indisponível → **teste manual executado**. `code-verify` (SweetClaude) indisponível → `verification-loop`.

---

## Fase 5.2 — voltar na área administrativa (TDD)

**Data:** 02/12/2026. **Ambiente:** Chrome, MockServer reiniciado em `mock_server`, `npm start`, `GET http://localhost:3000/health` → `{"status":"ok","service":"cuco-mock-server","version":"1.0.0"}`. **Comando app:** `flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:3000/api/v1`. **Conta admin:** `marcos@cuco.com.br` / `cuco123`. **Escopo:** somente navegação da lista de funcionários administrativos; nenhuma alteração no MockServer, Home, Escalas, Trocas, Notificações ou Perfil. **Push:** não.

### Skill `tdd-workflow` (ECC)

- **Caminho exigido:** `C:\Users\Suporte Tecnova\Desktop\VORNIA\node_modules\ecc-universal\skills\tdd-workflow\SKILL.md`
- **Existe + carregada:** `SKILL_PATH_OK`, `<skill_content name="tdd-workflow"># Skill: tdd-workflow ... Base directory for this skill: C:\Users\Suporte Tecnova\Desktop\VORNIA\node_modules\ecc-universal\skills\tdd-workflow</skill_content>`.
- **RED validado antes de produção:** `flutter test`, `EXIT=1`, `+123 -1`, falha `Found 0 widgets with key [<'admin_back_to_list'>]`; commit `test: testes RED do voltar na area administrativa`.
- **GREEN:** lista não é substituída por `SizedBox.shrink()`; `clearSelection()` limpa funcionário, erro e loading selecionado; botão `Voltar à lista`, key `admin_back_to_list`; teste admin `+1`, `flutter test test/scenes/admin`, `+7`, `All tests passed!`; commit `fix: botao voltar na lista de funcionarios admin`.
- Nenhum dado fixo de funcionário em `lib/scenes/admin`.

### Gate

- `grep` `Gabriel|Ana Ribeiro|Marcos|Colaborador|13,8|08:00` em `lib/scenes/admin/`: **nenhum match** (`NO_MATCHES_FIXED_EMPLOYEE_DATA`).
- `flutter analyze`: `EXIT=0`, **No issues found!**
- `flutter test` app: `EXIT=0`, **+124, All tests passed!**; log `C:\Users\Suporte Tecnova\AppData\Local\Temp\opencode\fase5-2\flutter-test.log`.
- `node --test` em `mock_server`: `EXIT=0`, **16/16**, `#fail 0`.
- `git diff --check`: sem erros.

### Ensaio admin no Chrome (visto na tela)

| # | Passo | Resultado | Observado na tela nesta fase |
|---|---|---|---|
| 1 | Login `marcos@cuco.com.br / cuco123` | **OK** | `#/admin`, `Administração`, key `admin_shell`; não Home de colaborador. |
| 2 | Lista funcionários | **OK** | key `employee_list`; `Ana Ribeiro`, `Colaboradora`, `ana@cuco.com.br`, `Gabriel Silveira`, `Colaborador`, `gabriel@cuco.com.br`; `Marcos Moraes`/`user-3` não aparece. |
| 3 | Gabriel → detalhe → voltar | **OK** | Detalhe `Gabriel Silveira`, `Cargo`, `Colaborador`, `gabriel@cuco.com.br`, `Escalas`, `Sem escalas.`, `Horas no mês`, `0h no mês`, `Ponto`, `2026-12-02`, `Recepção`, `Trocas`, `Sem trocas.`; `Voltar à lista` key `admin_back_to_list`; lista volta com `Ana Ribeiro` + `Gabriel Silveira`. |
| 4 | Ana → detalhe → voltar | **OK** | Detalhe `Ana Ribeiro`, `Cargo`, `Colaboradora`, `ana@cuco.com.br`, `Escalas`, `Recepção — Turno da manhã`, `Suporte — Turno da tarde`, `Recepção — Turno da manhã`, `Coverage — Turno da noite`, `Suporte — Turno da manhã`, `Recepção — Turno da tarde`, `Confirmada`, `Pendente`, `Cancelada`, `Ponto`, `Trocas`, `Horas no mês`; `Voltar à lista`; lista volta com `Ana Ribeiro` + `Gabriel Silveira`. |

**OK só com observação nesta fase. Nenhuma falha funcional.**
