> **Documento histórico; não referência atual.** Ver `README`, `docs/DESIGN-SYSTEM.md`, `docs/02`, `docs/03`, `docs/04`, `docs/PADROES`, `docs/TESTE-MANUAL`, `mock_server/README`. Confirmar no código/testes.

# Sprint 2 do Protótipo — Plano proposto

**Status:** proposta aguardando aprovação. **Execução:** nenhuma; nenhum código foi alterado neste documento.

**Objetivo:** fechar as duas pendências bloqueantes (sessão persistida e E2E) e alinhar as duas decisões em aberto (wireframes e backend real). Base de partida: 137 testes verdes (81 app + 56 design system).

---

## 1. Prioridades do sprint

| # | Item | Classificação | Resultado esperado |
|---|---|---|---|
| 1 | Persistência de sessão | Bloqueante | F5 no Web / reinício no mobile mantém o login e abre a Home |
| 2 | E2E automatizado | Bloqueante | `Login → Home → Registrar ponto` rodando com 1 comando |
| 3 | Alinhamento v4 × v6 | Decisão | Escopo claro: quais telas/estados do v6 entram |
| 4 | Backend do protótipo | Decisão do professor | **Manter MockServer**; garantir só consistência interna entre contrato, servidor e DTOs Dart |

Sequência: **1 → 2 → 3/4**. Itens 3 e 4 não bloqueiam 1 e 2.

---

## 2. Persistência de sessão (bloqueante)

### 2.1 Dependências autorizadas

- `flutter_secure_storage` — token JWT (Keychain no iOS, Keystore no Android, armazenamento criptografado no Web).
- `shared_preferences` — dados não sensíveis (último e-mail, preferências de UI).

As versões serão fixadas no `pubspec.yaml` e validadas em Web + emulador Android antes de seguir.

### 2.2 Desenho (MVVM preservado)

```mermaid
graph LR
  A[main async] --> B[SessionStorage.readToken]
  B --> C{token existe?}
  C -->|sim| D[AuthService.currentUser GET /me]
  D -->|200| E[appSession preenchido]
  D -->|401| F[storage.clear -> /splash]
  C -->|não| F
  E --> G[/main - Home]
  F --> H[/splash - 1,5 s -> /login]
```

| Camada | Mudança |
|---|---|
| `lib/data/services/session_storage.dart` | Interface `SessionStorage` (`read`, `save`, `clear`) + implementação com `FlutterSecureStorage`. Interface permite fake nos testes. |
| `lib/data/services/preferences_storage.dart` | Interface + implementação com `SharedPreferences` para dados não sensíveis. |
| `lib/core/bootstrap/session_bootstrap.dart` | Novo: lê token, valida com `GET /me`, preenche `appSession`; trata 401 limpando storage. |
| `lib/main.dart` | `main()` vira `async`: `ensureInitialized()` → bootstrap → `runApp`. Define `initialRoute = '/main'` quando há sessão, `/splash` quando não há. |
| `LoginViewModel` / `LoginCoordinator` | Sucesso no login salva o token antes de navegar. |
| `ProfileViewModel` / `HomeViewModel` (signOut) | Logout limpa token e preferências de sessão. |
| `ApiClient` | Opcional: centralizar tratamento de 401 para expirar a sessão em qualquer chamada. |

**Decisão de UX:** com sessão válida, abrir direto na Home (`/main`). A splash de 1,5 s fica apenas para partida fria sem sessão — atende à regra v6 de Não exibir flash e ao pedido de "abrir direto na Home". Se preferir manter a splash também nesse caso, é uma linha de alteração.

### 2.3 Critérios de aceite

- [ ] Login → F5 no Chrome → continua na Home com os mesmos dados.
- [ ] Login → reiniciar app no Android → continua na Home.
- [ ] Logout → F5 → vai para o login (token removido).
- [ ] Token inválido/expirado no storage → bootstrap limpa e abre o login, sem tela em branco.
- [ ] Nenhum token aparece em log, JSON, URL ou `shared_preferences`.
- [ ] `flutter analyze` limpo; cobertura ≥ 80% no código novo.

### 2.4 Testes (TDD)

- `test/services/session_storage_test.dart` — fake in-memory: salvar, ler, limpar.
- `test/core/session_bootstrap_test.dart` — token válido → sessão preenchida; 401 → storage limpo; sem token → segue para splash.
- `test/scenes/session_restore_test.dart` — cold start com token → Home; sem token → Login; logout → Login.
- `SharedPreferences.setMockInitialValues({})` nos testes de preferências.

### 2.5 Riscos

| Risco | Mitigação |
|---|---|
| `flutter_secure_storage` no Web depende de WebCrypto e origem segura | Testar em `localhost` e documentar limite; `http://localhost` é origem segura para a API Web Crypto |
| Keychain/iOS exige entitlements apenas para *keychain sharing* | Não usar access group;_configuração padrão basta |
| Versão do pacote muda a API (`AndroidOptions`, etc.) | Pinar versão e rodar analyze nos dois alvos |
| bootstrap assíncrono antes do `runApp` | Manter < 300 ms com timeout; fallback para login em falha |

---

## 3. E2E automatizado (bloqueante)

### 3.1 Escolha

**`integration_test` (oficial Flutter)** em vez de Patrol: cobre o fluxo web/mobile sem serviço extra, usa o mesmo `flutter test` e não exige configuração nativa adicional. Patrol fica como opção futura se precisarmos de notificações/permissões do sistema.

### 3.2 Dependência e estrutura

- `dev_dependencies: integration_test: sdk: flutter`
- `integration_test/app_test.dart` — suíte única, com `IntegrationTestWidgetsFlutterBinding.ensureInitialized()`.
- `integration_test/helpers.dart` — limpeza de storage, espera do splash, login helper.

### 3.3 Fluxo obrigatório

```
Login (ana@cuco.com.br / cuco123)
  → Home ("Olá, Ana", sino com 2 não lidas)
  → atalho "Ponto"
  → "Registrar saída"
  → assert: "Saída registrada às ..." visível
```

Assertions secundárias: URL/rota `#/main`, `find.text('Olá, Ana')`, `find.text('Registro de ponto')`.

### 3.4 Execução

```sh
cd mock_server && npm start            # pré-requisito do E2E
flutter test integration_test/app_test.dart \
  -d <device> \
  --dart-define=API_BASE_URL=http://localhost:3000/api/v1
```

- Alvo primário: emulador Android/web-server já usado no desenvolvimento.
- Web com ChromeDriver fica documentado como opcional.
- No CI: subir MockServer → aguardar `/health` → rodar `integration_test`.

### 3.5 Critérios de aceite

- [ ] Um comando roda o fluxo completo do zero, com storage limpo.
- [ ] Teste falha de verdade se o login ou o registro de ponto quebrar.
- [ ] MockServer fora do ar → falha com mensagem clara, não timeout silencioso.
- [ ] E2E não depende dos fakes de `test/fakes.dart` — usa a API real.

### 3.6 Riscos

| Risco | Mitigação |
|---|---|
| Splash de 1,5–2,2 s deixa o teste instável | Helper `waitForHome()` com `pumpAndSettle` + timeout explícito |
| Storage do E2E contaminado por execução anterior | `setUp` limpa `FlutterSecureStorage` e `SharedPreferences` |
| MockServer em memória reinicia entre testes | Cada teste faz login e semeia o que precisa |
| E2E Web lento | Rodar primeiro no emulador; web como smoke test |

---

## 4. Divergência v4 × v6 — recomendação

**Recomendação: adotar v6 como especificação funcional e v4 como baseline visual já implementado.** Não abandonar o v6: ele é a versão mais recente e contém os estados que o professor pediu.

| Item do v6 | Decisão proposta | Quando |
|---|---|---|
| "Link enviado" (tela 04) | Implementar: reaproveita a resposta 202 de `forgot-password`; é uma tela pequena | Sprint 2 (após bloqueantes) |
| Bloqueio após 5 tentativas | Implementar: exige contador no MockServer + mensagem genérica; é relevante para segurança | Sprint 2 (após bloqueantes) |
| Offline com cache | Não implementar no Sprint 2 — exige persistência de dados e estratégia de expiração | Sprint 3 |
| Demais estados v6 (erro, vazio, sucesso) | Já cobertos em grande parte; revisar no Sprint 3 | Sprint 3 |

Se a decisão for **v4 definitivo**, o v6 passa a ser apenas referência histórica: `docs/WIREFRAMES.md` deve registrar isso explicitamente e as telas 04/lockout saem do escopo. **Aguardando sua confirmação.**

---

## 5. Backend: MockServer permanece (decisão do professor)

**Não haverá integração com FastAPI neste sprint nem nos próximos.** O professor pediu que o protótipo continue usando o MockServer, e essa é a fonte da verdade do backend. O trabalho aqui é apenas manter a qualidade interna do que já existe:

1. `docs/03-api-contracts.md` continua sendo o contrato canônico dos 20 grupos de rota do MockServer.
2. Novos endpoints (se houver, ex.: lockout por 5 tentativas) seguem o mesmo envelope de erro e o mesmo padrão de DTO — sem divergir do servidor atual.
3. Os models Dart são validados contra as respostas reais do MockServer por testes de contrato (`fromJson`/`toJson`), sem gerar código de outro backend.
4. Não incluir neste escopo: FastAPI, PostgreSQL, RLS/`request.jwt.claims`, migrações ou troca de `API_BASE_URL` para outro serviço.

> Se, no futuro, o professor pedir o backend real, a integração vira um sprint separado — até lá, o MockServer é o backend oficial do protótipo.

---

## 6. Gate de aprovação — aprovado em 28/11/2026

1. Persistência: abrir direto na Home com sessão válida — **aprovado e implementado**.
2. E2E: `integration_test` com o fluxo Login → Home → Ponto — **aprovado e implementado**.
3. Wireframes: **v6 como especificação funcional** (04 + lockout implementados) e v4 como baseline visual — **decisão aprovada**.
4. Backend: **MockServer permanece** como backend oficial do protótipo — **decisão registrada**.

---

## 7. Execução e evidência

```
node --check mock_server/server.js                         → OK
flutter analyze (app)                                      → No issues found
flutter test (app)                                         → 90/90 PASS
flutter test (design_system)                               → 56/56 PASS
flutter test integration_test/app_test.dart -d flutter-tester → 1/1 PASS
Lockout real (5 falhas)                                    → 423 too_many_attempts
```

**Entregue:** `flutter_secure_storage` + `shared_preferences`, `SessionStorage`/`PreferencesStorage` com fakes, `SessionManager`, `SessionBootstrap`, login e logout persistidos, `integration_test` do fluxo crítico, tela "Link enviado" com reenvio e bloqueio por 5 tentativas no MockServer.

**Riscos residuais:** sessão em memória no Chrome depende de origem segura (localhost OK); `flutter-tester` usa storages em memória por injeção, então o E2E não exercita o plugin nativo; Windows exige Developer Mode para builds desktop com plugins, por isso o E2E roda em `flutter-tester`.

Ao final do Sprint 2, entregamos resumo, o que falta e riscos abertos, e paramos antes do Sprint 3.
