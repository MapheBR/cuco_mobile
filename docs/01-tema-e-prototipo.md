# 01 — Tema, Protótipo e Wireframes

> **Versão 2 — 27/11/2026.** Inclui a nova **Splash** (o cuco voando saiu do login) e wireframes de alta qualidade para todas as telas e estados.
> Versão visual navegável: [`wireframes.html`](wireframes.html) — abra no navegador.

## 1. Tema: CUCO — Gestão de Escalas

O **CUCO** resolve um problema real: acompanhar escalas de trabalho sem planilhas espalhadas. O cuco que "cantarola o próximo turno" comunica pontualidade e leveza; o relógio no peito reforça a ideia de tempo.

- **Público:** colaboradores em turno (recepção, suporte, operações) e gestores.
- **Trabalho que o app faz:** responder "quando eu trabalho?", "onde?" e "confirmo ou não?".
- **Primeiro viewport:** o próximo turno — nunca copy de marketing.

### Identidade visual

| Papel | Token | Hex | Uso |
|---|---|---|---|
| Marca | `primary` | `#0B1B3D` | Splash, app bar, botão principal, texto |
| Acento | `accent` | `#F58220` | Bico do cuco, barra de progresso, pendente |
| Tinta | `onSurface` | `#141B2E` | Texto principal |
| Papel | `background` | `#F5F7FA` | Fundo das telas |
| Superfície | `surface` | `#FFFFFF` | Sheet, cards |
| Médio | `onSurfaceMuted` | `#667085` | Texto secundário |
| Confirmada | `confirmed` | `#2E9E6B` | Status positivo |
| Cancelada | `cancelled` | `#D64545` | Status negativo / erro |

Tipografia: família da plataforma, escala intencional (28/700 títulos, 40/700 números com tabulares, 17/600 itens, 15/400 corpo, 11/600 rótulos em sentence case).

---

## 2. Fluxo de navegação

```mermaid
flowchart LR
    S[Splash · 2,2s] -->|timer| L[Login]
    L -->|credenciais válidas| H[Home · Dashboard]
    H -->|toque no turno| D[Detalhe da Escala]
    H -->|Perfil| P[Perfil]
    D -->|confirmar| D
    D -->|voltar| H
    P -->|sair| L
```

---

## 3. Wireframes

Legenda: `[ botão ]` · `< ícone` · `────` divisor · `●` marcador colorido · `▓` superfície elevada.
Medidas de referência: viewport 360×800dp; padding lateral 16dp; raio de card 16dp; raio do sheet 28dp.

### 3.1 Splash — `lib/scenes/splash/`

```
┌──────────────────────────────────┐  navy #0B1B3D
│                                  │
│                                  │
│            ╭──────╮              │  cuco 190dp
│           ╱  ◉  ▸ ╲   ─ ─        │  voando: asas + linhas
│          │  (◷)    │              │  de velocidade (seno)
│           ╲______╱                │
│                                  │
│              CUCO                 │  wordmark 96dp, branco
│        Gestão de escalas          │  15/400, 75% opacidade
│                                  │
│            ▓▓▓▓░░░░░░            │  barra 168×4, laranja
│   Preparando sua próxima escala   │  11/600, 60% opacidade
│                                  │
└──────────────────────────────────┘
```

| Elemento | Componente | Estado / comportamento |
|---|---|---|
| Cuco voando | `CucoFlyingBird(onDark: true)` | Loop senoidal contínuo 2400ms; `isFlying` desliga em reduced-motion |
| Nome | `CucoLogo(onDark: true)` | Wordmark "CUCO" em branco |
| Progresso | `CucoSplash(progress)` | `TweenAnimationBuilder` 0→1 na `SplashViewModel.duration` |
| Navegação | `SplashViewModel` + `SplashCoordinator` | Timer 2200ms → `pushReplacementNamed('/login')` |

### 3.2 Login — `lib/scenes/login/`

```
┌──────────────────────────────────┐  navy #0B1B3D
│                                  │
│              CUCO                 │  wordmark 52dp (sem cuco)
│                                  │
│   ╭────────────────────────────╮  │  sheet branco
│   │  Seu turno começa aqui.    │  │  28/700 — sentence case
│   │  Entre para ver suas       │  │  15/400 muted
│   │  escalas e confirmar.      │  │
│   │                            │  │
│   │  [ E-mail                  ]│  │  ícone + label + hint
│   │  [ Senha              👁 ]  │  │  toggle mostrar/ocultar
│   │  ⚠ E-mail ou senha incorretos│ erro semântico (quando há)
│   │                            │  │
│   │  [      Entrar →           ]│  │  primary, ícone, loading
│   ╰────────────────────────────╯  │
└──────────────────────────────────┘
```

| Elemento | Componente | Estado |
|---|---|---|
| Palco | `AuthBackdrop` | `Flexible` 2:8 — nunca overflow com teclado |
| Marca | `CucoLogo(onDark: true)` | Estática; sem animação |
| Headline | `AuthHeadline` | "Seu turno começa aqui." |
| Campos | `AppTextField`, `PasswordField` | erro por campo, obscure, autofill |
| Ação | `AppButton` | `isLoading`, desabilitado durante validação |

### 3.3 Home — `lib/scenes/home/`

```
┌──────────────────────────────────┐
│ CUCO                       ◔     │  app bar + logo 30dp
├──────────────────────────────────┤
│  Olá, Ana                        │  28/700
│  quinta, 27 de novembro          │  15/400 muted
│                                  │
│ ╭──────────────────────────────╮ │  ▓ hero navy, raio 28
│ │ Próximo turno           ◔    │ │  15 w600 branco 85%
│ │                              │ │
│ │  28   quinta, novembro        │ │  40/700 tabular + 15/400
│ │        Recepção               │ │  17/600 branco
│ │  08:00 – 16:00                │ │  22/700 laranja tabular
│ │  Recepção — Turno da manhã    │ │  15/400 branco 85%
│ │  ( Confirmada )               │ │  chip verde
│ ╰──────────────────────────────╯ │
│                                  │
│   6        3        48h          │  26/700 tabular
│  escalas  confirmadas trabalhadas│  13/400 muted
│  ──────────────────────────────   │  divisor 1px
│                                  │
│  Suas escalas                    │  11/600 sentence case
│  [Todas][Confirmadas][Pendentes] │  chips filtráveis
│                                  │
│  08:00  ● Recepção               │  timeline
│  16:00  │ Turno da manhã          │  ( Confirmada )
│         │                        │
│  13:00  ● Suporte                │  ( Pendente )
│  21:00  │                        │
├──────────────────────────────────┤
│  ▣ Escalas        ◯ Perfil       │  NavigationBar
└──────────────────────────────────┘
```

| Elemento | Componente | Estado |
|---|---|---|
| Próximo turno | `NextShiftHero` | Única superfície elevada; `onTap` abre detalhe |
| Resumo | `StatStrip` | Sem card; números tabulares |
| Filtro | `ShiftFilterBar` | 4 chips; troca recarrega a lista |
| Lista | `ShiftTimelineTile` | Marcador por status; `isLast` remove a linha |
| Estados | `StateView.loading/empty/error` | Retry recarrega |

### 3.4 Detalhe da Escala — `lib/scenes/shift_detail/`

```
┌──────────────────────────────────┐
│ < Detalhe da escala              │
├──────────────────────────────────┤
│  28                 ( Confirmada)│  40/700 + chip
│  sábado, 28 de novembro          │  15/400 muted
│                                  │
│  Recepção — Turno da manhã       │  28/700
│  Recepção                        │  17/400
│                                  │
│  08:00 ━━━━━━━━━━●━━ 16:00        │  barra 4px por status
│                                  │
│  ──────────────────────────────   │
│  Duração              8h         │  15/400 + 14/600
│  Colaborador          Ana Ribeiro│
│  ──────────────────────────────   │
│  Observações                     │  14/600
│  Levar crachá.                   │  15/400
│                                  │
│  [   ✓ Confirmar escala         ]│  primary, só se pendente
│  ✓ Escala confirmada              │  estado final
└──────────────────────────────────┘
```

| Elemento | Componente | Regra |
|---|---|---|
| Dia | `Text(displayLarge)` | `tabularFigures`, do model via `ShiftFormatter` |
| Status | `ShiftStatusChip` | cor semântica por status |
| Horário | `_TimeRail` | `Flexible` + ellipsis em telas estreitas |
| Dados | `_InfoRow` | `Flexible`, divisórias finas |
| Corpo | `SingleChildScrollView` | conteúdo longo nunca estoura |
| Ação | `AppButton` | `canConfirm` apenas para `pending` |

### 3.5 Perfil — `lib/scenes/profile/`

```
┌──────────────────────────────────┐
│ < Perfil                         │
├──────────────────────────────────┤
│                                  │
│              ◯                   │  AppAvatar 96dp
│           ( AR )                 │  iniciais
│         Ana Ribeiro              │  28/700 centralizado
│       ana@cuco.com.br            │  15/400 muted
│                                  │
│  ──────────────────────────────   │
│  ID                   user-1     │
│  ──────────────────────────────   │
│  Perfil             Colaborador  │
│  ──────────────────────────────   │
│                                  │
│  [   ⎋ Sair da conta            ]│  secondary
└──────────────────────────────────┘
```

| Elemento | Componente | Estado |
|---|---|---|
| Avatar | `AppAvatar` | Iniciais quando não há imagem |
| Dados | `_InfoRow` | Divisórias em vez de cards |
| Saída | `AppButton.secondary` | `isLoading` durante logout |

---

## 4. Estados especiais

```
  CARREGANDO             VAZIO                    ERRO
┌───────────────┐   ┌───────────────┐   ┌──────────────────┐
│      ◌        │   │     ▢         │   │       !          │
│  Carregando   │   │ Nenhuma escala│   │ Falha na API     │
│  escalas...   │   │ para este     │   │                  │
│               │   │ filtro.       │   │ [ Tentar novamente]
└───────────────┘   └───────────────┘   └──────────────────┘
```

`StateView.loading()` · `StateView.empty()` · `StateView.error(message, onRetry)`.

## 5. Acessibilidade e responsividade

- Área de toque mínima 44dp em chips, ícones e botões.
- `Semantics` em imagens, botões e linhas do timeline; `liveRegion` em erros.
- Tabular figures em todos os números que mudam.
- Layout validado em 320×480, 360×800 e constraint extrema 1×1 (backdrop de login).
- Sem animação não solicitada fora da splash; `isFlying: false` respeita reduced-motion.
