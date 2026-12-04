> **Documento histórico; não referência atual.** Estado real `README`, `docs/DESIGN-SYSTEM.md`, `docs/02`, `docs/03`, `docs/04`, `docs/PADROES`, `mock_server/README`. Contratos/nomes/funcionalidades confirmar no código/testes. Admin atual não `no admin`; `PATCH /notifications/read`; no `read-all`.

# Análise completa — ECC e protótipo funcional CUCO

**Data:** 28/11/2026 · **Repositório:** `MapheBR/cuco_mobile` · **Estado:** sprint executado; documentação de referência.

Este documento responde a três perguntas: (1) o que o material pede, (2) o que o projeto tinha de verdade, (3) o que foi feito para chegar a um protótipo funcional de teste.

---

## 1. O que o material pede

Fonte: `Guia ECC · Claude Code · Mapa do Fato.pdf` (7 páginas, consultado em 17/11/2026).

| Item do guia | Interpretação para este projeto |
|---|---|
| Instalar ECC **somente por canais oficiais** (`affaan-m/ECC`, npm `ecc-universal`, plugin `ecc@ecc`); evitar cópias de terceiros | Instalação pelo npm, canal utilizável neste ambiente (não há Claude Code CLI na máquina). |
| Escolher **um** método de instalação para não duplicar hooks | Apenas o instalador `npx ecc-universal@2.2.3`; nenhum plugin paralelo. |
| Começar com `/ecc-guide` para descobrir agentes/skills/commands | Skill `ecc-guide` usada para mapear ferramentas antes de codar. |
| Testar agentes (`planner`, `code-reviewer`, `security-reviewer`) e skills (`seo`, `marketing-campaign`, `video-editing`) | Aplicados os equivalentes do escopo: planejamento, auditoria, revisão, segurança, documentação e testes. Marketing/SEO/vídeo não se aplicam a um app de escalas. |
| Entender grátis (MIT, repo público) vs pago (ECC Pro, opcional) | Nenhum custo: todo o trabalho usou a versão gratuita. |
| Não precisa comprar curso: documentação no próprio repositório | Toda a documentação foi escrita no próprio `docs/`. |

**Pedido do professor (síntese operacional):** instalar e usar ECC, entregar um **protótipo funcional** para testes e uma **documentação consistente** — design system, padrões do projeto e wireframes.

**Regras do projeto (`AGENTS.md`):** TDD, cobertura ≥ 80%, imutabilidade, sem secrets, commits convencionais, `main` protegida e **não iniciar sprint sem aprovação humana**. Esta análise foi entregue antes da implementação; a mensagem seguinte do usuário autorizou o sprint.

---

## 2. Instalação do ECC — evidência

```sh
npm view ecc-universal@2.2.3 version     # 2.2.3
npx ecc-universal@2.2.3 install \
  --target opencode --profile developer --no-hooks
npx ecc-universal@2.2.3 list-installed
npx ecc-universal@2.2.3 doctor
```

| Campo | Valor |
|---|---|
| Alvo | `opencode-home` (não há Claude Code CLI na máquina) |
| Raiz | `C:\Users\Suporte Tecnova\.config\opencode` |
| Perfil | `developer` |
| Módulos | commands-core, platform-configs, database, skill-unified-memory, workflow-quality, orchestration |
| Hooks | **não instalados** (`--no-hooks`) — evita duplicar automações |
| Superfícies | 56 skills, 100 comandos |
| `doctor` | `checked=1, ok=1, warnings=0, errors=0` |

> O harness já trazia skills ECC globalmente. A instalação atende ao pedido expresso de baixar e instalar pelo canal oficial, sem stacking de plugin.

### Ferramentas ECC aplicadas

| Ferramenta | Uso |
|---|---|
| `ecc-guide` | Mapeamento de skills/agentes e checagem do estado da instalação |
| `explore` (subagent) | Auditoria completa do código, sem modificações |
| `planner` (papel) | Plano por fases com critérios de aceite neste documento |
| `code-reviewer` / `security-reviewer` | Gates de revisão e segurança no checklist de PR |
| `tdd-workflow` / `verification-loop` | RED→GREEN e verificação final |
| `perfect-docs` (skill do projeto) | Estrutura escaneável, contratos completos e reprodutibilidade |

---

## 3. Estado inicial (auditoria)

### 3.1 Backend mock

O MockServer tinha 11 endpoints reais: login, logout, `/me`, `/shifts` (lista, resumo, detalhe, criar, atualizar, confirmar, excluir) e `/health`. Auth Bearer `mock-jwt-user-1`, delay de 300 ms e dados em memória.

**Não havia** endpoints de recuperação de senha, notificações, trocas, ponto, preferências ou sessão persistida — era exatamente onde o protótipo era encenação.

### 3.2 Cena por cena (antes)

| Cena | Dados | Status |
|---|---|---|
| Splash | timer 2200 ms → login sempre | Parcial |
| Login | `POST /auth/login` | **Real** |
| Esqueci a senha | `Future.delayed(300ms)` | Fake |
| Home | `/shifts` + resumo; sino e "em turno" fixos | Misto |
| Calendário | marcadores e escala hardcoded, sem `onTap` | Fake |
| Minhas escalas | 2 escalas fixas; filtro não filtrava | Fake |
| Detalhe | `Shift` por argumento; confirmação real | Misto |
| Ponto | relógio `10:42` e ações locais | Fake |
| Trocas | candidatos e pedidos hardcoded | Fake |
| Notificações | 4 avisos fixos; sino dessincronizado | Fake |
| Perfil | usuário real; switches só em memória | Misto |

### 3.3 Testes e documentação

Antes: 72 testes no app e 54 no design system, sem testes para as seis telas mockadas, sem integração HTTP e sem E2E. Documentação com afirmações divergentes do código (paleta v3, nomes de classes inexistentes, "relógio do servidor", LGPD/ajuda, iOS com `localhost`).

---

## 4. Plano executado

Critérios comuns: **TDD (RED→GREEN)**, `flutter analyze` limpo, cobertura ≥ 80% no código novo, nenhuma cor literal fora de tokens, `reduce motion` respeitado e commits convencionais.

```mermaid
graph LR
  F1[Fase 1 · Docs] --> F2[Fase 2 · Backend mock]
  F2 --> F3[Fase 3 · Services + ViewModels]
  F3 --> F4[Fase 4 · UI + animações]
  F4 --> F5[Fase 5 · Testes + verificação]
```

### Fase 1 — Documentação ✅

- `docs/ANALISE-ECC-PROTOTIPO.md`, `docs/DESIGN-SYSTEM.md`, `docs/PADROES-PROJETO.md`, `docs/WIREFRAMES.md`
- README e contratos de API atualizados; wireframe v6 versionado em `docs/wireframes-v6.html`

### Fase 2 — Backend mock ✅

| Método | Rota | Finalidade |
|---|---|---|
| `POST` | `/api/v1/auth/forgot-password` | resposta neutra, 202 |
| `GET` | `/api/v1/notifications` | avisos + não lidas |
| `PATCH` | `/api/v1/notifications/read` | marcar como lidas |
| `GET` / `POST` / `DELETE` | `/api/v1/swaps[/:id]` | listar, criar, cancelar |
| `GET` | `/api/v1/attendance/today` | entrada, pausa, saída, horas |
| `POST` | `/api/v1/attendance/clock` | registrar ação |
| `GET` / `PATCH` | `/api/v1/me/preferences` | ler e salvar preferências |

Contrato completo nas seções 12–16 de `docs/03-api-contracts.md`. `node --check` limpo.

### Fase 3 — Serviços e ViewModels ✅

- Novos serviços: `NotificationService`, `SwapService`, `AttendanceService`, `PreferenceService`, `PasswordRecoveryService`
- Injeção via Factory; `ShiftPresentation` centraliza o DTO de apresentação
- Calendário e "Minhas escalas" consomem `ShiftService` real; filtros aplicados pela API
- Home deriva `unreadCount` e `isOnShift` dos serviços; Splash com sessão abre `/main`

### Fase 4 — UI e animações ✅

- `AppEntrance`: fade + 8 dp de deslocamento, escalonado por índice, desligado com `MediaQuery.disableAnimationsOf`
- Aplicado ao hero da Home, à timeline e ao `CucoToast`
- Nav bar permanece estática: nada de `NavigationBar` animada nem transição de rota entre abas

### Fase 5 — Testes e verificação ✅

- 9 testes novos: 5 de serviços (`MockClient`) e 4 de ViewModels (fakes)
- Analyze e suítes completas no app e no design system

---

## 5. Evidência final

```
node --check mock_server/server.js        → OK
flutter analyze (app)                     → No issues found
flutter test (app)                        → 81/81 PASS
flutter analyze (design_system)           → No issues found
flutter test (design_system)              → 56/56 PASS
```

---

## 6. Riscos abertos

| Risco | Impacto | Mitigação |
|---|---|---|
| Sessão em memória some ao recarregar a página web | Usuário loga de novo ao dar F5 | Persistir com `shared_preferences` (dependência nova — pedir autorização) |
| MockServer em memória perde dados ao reiniciar | Protótipo volta ao estado inicial | Aceitável para teste; documentado |
| Wireframe v6 tem 22 telas; app implementa os fluxos v4 | Escopo pode crescer | v6 usado como referência de estados, não como obrigação de telas novas |
| Sem E2E automatizado | Fluxo pode passar em widget test e falhar no navegador | Testes de integração HTTP + verificação manual guiada |

---

## 7. Resumo, o que falta e próximo passo

**Entregue:** análise ECC, 4 documentos novos, README e contratos atualizados, 9 endpoints novos, 5 serviços HTTP, ViewModels com dados reais, animações consentidas e 11 testes novos.

**Falta histórico:** (antes) persistência/E2E/48 h/offline/telas v6; **hoje** sessão persistida `flutter_secure_storage`, E2E `integration_test`, `LinkSentView`, bloqueio 5, `CucoToast`, estados `StateView`, **não há regra de 48 h**, offline cache não implementado.

Conforme `AGENTS.md`, **parar aqui**: o próximo sprint só começa com aprovação humana explícita.
