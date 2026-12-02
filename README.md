# CUCO — Gestão de Escalas (Mobile II)

Aplicativo Flutter de **gestão de escalas de trabalho**. O colaborador entra com e-mail/senha, vê o resumo das suas escalas, filtra por status, abre o detalhe e confirma escalas pendentes.

Projeto desenvolvido em fases, seguindo os padrões de arquitetura MVVM e Design System estudados em aula, com MockServer versionado no repositório.

---

## Sumário

- [Arquitetura](#arquitetura)
- [Estrutura de pastas](#estrutura-de-pastas)
- [Como rodar](#como-rodar)
  - [1. MockServer](#1-mockserver)
  - [2. Sample App do Design System](#2-sample-app-do-design-system)
  - [3. App principal](#3-app-principal)
- [Credenciais de teste](#credenciais-de-teste)
- [Validação](#validação)
- [Documentação](#documentação)
- [Checklist de entrega](#checklist-de-entrega)

---

## Arquitetura

**MVVM com injeção de dependências via construtor**, sem pacotes externos de gerenciamento de estado:

| Camada | Responsabilidade |
|---|---|
| `View` (`*_view.dart`) | Renderiza o estado da ViewModel usando componentes do Design System e encaminha eventos |
| `ViewModel` (`*_view_model.dart`) | `ChangeNotifier` com estado (`isLoading`, `errorMessage`, dados), validações e ações |
| `Model` (`lib/data/models/`) | DTOs imutáveis com `fromJson`/`toJson` fiéis ao contrato da API |
| `Service` (`lib/data/services/`) | Comunicação HTTP com o MockServer e mapeamento de status codes |
| `Coordinator` | Navegação entre cenas, fora da View |
| `Factory` | Monta a cena com suas dependências injetadas |

O fluxo completo e os diagramas estão em [`docs/04-arquitetura-mvvm.md`](docs/04-arquitetura-mvvm.md).

### Cenas

| Cena | Arquivos | O que faz |
|---|---|---|
| Splash | `lib/scenes/splash/` | **Logo oficial completa** flutuando + progresso; com sessão, abre o Início |
| Login | `lib/scenes/login/` | **Logo oficial completa**, campos com rótulo, bloqueio após 5 tentativas |
| Recuperar senha | `lib/scenes/forgot_password/` | Envio real de link + tela "Verifique seu e-mail" com reenvio em 45 s |
| Início | `lib/scenes/home/` | Próximo turno, atalhos, stat bar, sino real e 4 abas em casca persistente |
| Calendário | `lib/scenes/calendar/` | Visão mensal com marcadores vindos da API; toque abre o detalhe |
| Escalas | `lib/scenes/shifts/` | Lista da API com filtros aplicados e agrupamento por semana |
| Notificações | `lib/scenes/notifications/` | Avisos da API, "marcar lidas" sincronizado com o sino |
| Detalhe | `lib/scenes/shift_detail/` | Ticket do turno, confirmação real, Trocar e Ponto |
| Ponto | `lib/scenes/attendance/` | Entrada, pausa e saída registradas no servidor |
| Trocas | `lib/scenes/swaps/` | Consulta, solicitação e cancelamento reais em folha inferior |
| Perfil | `lib/scenes/profile/` | Preferências persistidas no servidor e saída confirmada |

---

## Estrutura de pastas

```
.
├── AGENTS.md                    # diretrizes de engenharia
├── docs/
│   ├── 01-tema-e-prototipo.md
│   ├── 02-design-system.md
│   ├── 03-api-contracts.md
│   ├── 04-arquitetura-mvvm.md
│   ├── ANALISE-ECC-PROTOTIPO.md
│   ├── DESIGN-SYSTEM.md
│   ├── PADROES-PROJETO.md
│   ├── WIREFRAMES.md
│   ├── wireframes.html
│   └── wireframes-v6.html
├── .opencode/
│   ├── agents/                  # tech-lead, design-system-dev, flutter-mvvm-dev, qa-reviewer, tech-writer
│   └── skills/                  # phased-delivery, flutter-design-system, flutter-mvvm-architecture, api-and-mock-server, perfect-docs
├── lib/
│   ├── main.dart
│   ├── core/config/             # base URL via --dart-define
│   ├── core/network/            # ApiClient + ApiException
│   ├── data/models/             # User, AuthResponse, Shift, ShiftPage, ShiftSummary
│   ├── data/services/           # AuthService, ShiftService
│   ├── scenes/                  # splash, login, home, shift_detail, profile (MVVM)
│   └── shared/                  # sessão, navigator, formatadores
├── test/                        # ViewModels, models, services e testes de widget
├── mock_server/                 # servidor Node sem dependências
└── packages/design_system/
│   ├── assets/brand/            # arte oficial CUCO (logo, wordmark e pássaro)
│   ├── lib/src/tokens/          # cores, tipografia, espaçamento, raios, durações
│   ├── lib/src/theme/           # AppTheme + AppSemanticColors
│   ├── lib/src/components/      # componentes base + componentes CUCO
│   ├── test/                    # testes de widget
│   └── example/                 # Sample App (galeria interativa)
```

---

## Como rodar

### 1. MockServer

Requer Node.js 18+ (testado com Node 22). **Sem `npm install`** — não há dependências externas.

```sh
cd mock_server
npm start
```

Saída esperada:

```
CUCO MockServer rodando em http://localhost:3000
Delay simulado: 300ms
Login: ana@cuco.com.br / cuco123
```

Health check: `http://localhost:3000/health`.

### 2. Sample App do Design System

```sh
cd packages/design_system/example
flutter pub get
flutter run
```

A galeria exibe: Tokens, Botões, Campos, Listas, Estados, Marca (logo + cuco voando), Escalas e **Reforma** (próximo turno, stat strip, timeline e backdrop de login), com alternância de tema claro/escuro.

### 3. App principal

```sh
flutter pub get
flutter run
```

O padrão é escolhido automaticamente pela plataforma (`AppConfig.baseUrl`):

- **Web:** `http://localhost:3000/api/v1`
- **Desktop (Windows/Linux/macOS):** `http://localhost:3000/api/v1`
- **Emulador Android:** `http://10.0.2.2:3000/api/v1`
- **iOS simulator:** `http://localhost:3000/api/v1`
- **Dispositivo físico/android ou outra máquina:** use o IP da máquina na rede via `--dart-define=API_BASE_URL=...`

No Android, `android/app/src/main/AndroidManifest.xml` declara `INTERNET` e `usesCleartextTraffic="true"` para permitir HTTP local no emulador.

Para Web, se quiser explicitar:

```sh
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:3000/api/v1
```

> O MockServer **precisa estar rodando** (`cd mock_server && npm start`). Se ele estiver parado, o login falha com `net::ERR_CONNECTION_TIMED_OUT` no navegador ou `network_error` no app.

> Antes: o padrão era sempre `10.0.2.2`, que é inalcançável no navegador — era essa a causa do `ERR_CONNECTION_TIMED_OUT`. Agora o Web usa `localhost`.

**Fluxo de demonstração (v4):** splash (logo completa flutuando) → login → Início (atalhos) → Calendário → Minhas escalas → Notificações → Detalhe → Ponto / Trocar → Trocas → Perfil → sair com confirmação.

---

## Credenciais de teste

| E-mail | Senha |
|---|---|
| `ana@cuco.com.br` | `cuco123` |

Token Bearer (para chamadas manuais): `mock-jwt-user-1`.

---

## Validação

Rode antes de abrir o PR:

```sh
# App
flutter analyze
flutter test

# Design System
cd packages/design_system && flutter analyze && flutter test

# Sample App
cd packages/design_system/example && flutter analyze
```

Estado atual: **`flutter analyze` sem issues** e **95 testes do app + 56 testes do Design System passando**, mais **1 E2E** (`integration_test/app_test.dart`). Cobertura: splash, viewport pequeno (320×480), constraint 1×1, arte da marca, sublinhado em fundo navy, casca de abas persistente (barra estática), serviços HTTP do protótipo, ViewModels com dados reais, persistência de sessão, expiração por 401 e estados v6. Token JWT fica **somente** no `flutter_secure_storage`; `shared_preferences` guarda apenas o último e-mail. Animações de entrada (`AppEntrance`) respeitam `reduzir animações`; a nav bar nunca anima.

### Teste E2E (fluxo crítico)

```sh
cd mock_server && npm start
flutter test integration_test/app_test.dart -d flutter-tester \
  --dart-define=API_BASE_URL=http://localhost:3000/api/v1
```

O E2E usa storages em memória (injeção em `main()`) e o MockServer real: Login → Home → Registrar ponto. Web e desktop exigem recursos de plataforma não disponíveis neste ambiente; `flutter-tester` é o alvo suportado.

### Teste manual da persistência de sessão (professor)

O E2E **não** exercita o plugin `flutter_secure_storage` (usa storages em memória). Para validar o plugin de verdade, faça o passo a passo abaixo.

**Preparação (uma vez):**

```sh
cd mock_server && npm start          # deixe esta janela aberta
```

**Chrome (Web):**

1. Na raiz do projeto:
   ```sh
   flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:3000/api/v1
   ```
2. Entre com `ana@cuco.com.br` / `cuco123`. Confirme que a Home abre.
3. Pressione **F5** (ou Ctrl+R). Resultado esperado: a app abre **direto na Home**, sem splash e sem pedir login.
4. Abra DevTools (F12) → **Application → Storage → Local Storage → http://localhost:8080**. O token fica em uma chave `flutter.SecureStorage...` cifrada. **Não** deve existir nenhuma chave com o JWT em claro (nem em `shared_preferences`/`Local Storage`).
5. No app, va em **Perfil → Sair da conta → Confirmar**. Pressione **F5**. Resultado esperado: tela de login.
6. (Opcional) Para simular token expirado: altere `mock_server/server.js` temporariamente para devolver 401 em `GET /me`, reinicie o servidor e dê F5. Resultado esperado: login com o aviso **"Sessão expirada, faça login novamente."**

**Emulador Android:**

1. Inicie um emulador e confirme com `adb devices`.
2. Descubra o ID (`adb devices`) e rode:
   ```sh
   flutter run -d <id> --dart-define=API_BASE_URL=http://10.0.2.2:3000/api/v1
   ```
3. Entre com as mesmas credenciais.
4. Force o encerramento e reabra:
   ```sh
   adb shell am force-stop com.example.carteira_digital
   adb shell monkey -p com.example.carteira_digital -c android.intent.category.LAUNCHER 1
   ```
   Resultado esperado: Home direto, sem login.
5. No Perfil, saia da conta, force o encerramento novamente e reabra: deve aparecer o login.
6. Para inspecionar o storage seguro (Android 11+ com depuração):
   ```sh
   adb shell run-as com.example.carteira_digital ls -R files | grep -i secure
   ```
   O arquivo existe e não contém o token em texto plano.

**Bloqueio por 5 tentativas:** faça 5 logins com senha errada no MockServer; o 5º responde `423 too_many_attempts` e a tela mostra o aviso de bloqueio por 60 s.

Ver [`docs/ANALISE-ECC-PROTOTIPO.md`](docs/ANALISE-ECC-PROTOTIPO.md) e [`docs/SPRINT-2-PLANO.md`](docs/SPRINT-2-PLANO.md).

**Identidade v4:** a arte oficial da marca (pássaro + wordmark `cuco`) vem de `packages/design_system/assets/brand/` e aparece na splash e na entrada do app; nas telas internas, apenas o wordmark. A logo é sempre a mesma — as formas não são redesenhadas em `CustomPainter` e a tipografia não depende de fonte instalada. Paleta: navy `#0B1B3D` + laranja `#FF7A00`.

---

## Documentação

| Arquivo | Conteúdo |
|---|---|
| [`docs/01-tema-e-prototipo.md`](docs/01-tema-e-prototipo.md) | Tema CUCO, paleta, tipografia e wireframes de todas as telas |
| [`docs/wireframes.html`](docs/wireframes.html) | **Wireframes v4** (14 telas, estados, marca e tokens) — abra no navegador |
| [`docs/PLANO-MUDANCA-V4.md`](docs/PLANO-MUDANCA-V4.md) | Plano da mudança de identidade |
| [`docs/02-design-system.md`](docs/02-design-system.md) | Tokens, tema e catálogo de componentes com props |
| [`docs/03-api-contracts.md`](docs/03-api-contracts.md) | Todos os endpoints: headers, request, status codes e responses |
| [`docs/04-arquitetura-mvvm.md`](docs/04-arquitetura-mvvm.md) | Camadas, injeção de dependências e diagramas Mermaid |
| [`docs/05-direcao-visual.md`](docs/05-direcao-visual.md) | **Legado:** direção visual v3 (paleta antiga) — não usar como referência |
| [`docs/DESIGN-SYSTEM.md`](docs/DESIGN-SYSTEM.md) | **Referência atual:** tokens, marca, componentes e acessibilidade |
| [`docs/PADROES-PROJETO.md`](docs/PADROES-PROJETO.md) | **Referência atual:** MVVM, Factory/Coordinator, DI, testes, segurança e Git |
| [`docs/WIREFRAMES.md`](docs/WIREFRAMES.md) | **Índice:** v4/v6, 22 telas e mapa tela → arquivo → status |
| [`docs/wireframes-v6.html`](docs/wireframes-v6.html) | **Wireframes v6** (22 telas/estados, padrões de experiência) |
| [`docs/ANALISE-ECC-PROTOTIPO.md`](docs/ANALISE-ECC-PROTOTIPO.md) | Análise ECC, auditoria do protótipo e plano do Sprint 1 |
| [`docs/SPRINT-2-PLANO.md`](docs/SPRINT-2-PLANO.md) | Plano do Sprint 2: sessão persistida, E2E e estados v6 |
| `.opencode/skills/frontend-design/SKILL.md` | Skill de design visual aplicada na reforma |

---

## Checklist de entrega

- [x] Fase 1 — tema, protótipo, tokens, componentes, Sample App e contratos de API
- [x] Fase 2 — MockServer funcional + telas MVVM (Login, Home, Detalhe, Perfil)
- [x] Fase 3 — testes unitários e de widget, auditoria e documentação
- [x] Reforma visual das 4 telas com `frontend-design`, mantendo MVVM e Design System
- [x] `flutter analyze`: 0 erros e 0 warnings
- [x] `flutter test`: 100% dos testes passando
- [x] MockServer versionado no repositório
