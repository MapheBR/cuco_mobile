> **Documento histórico; não referência atual.** Ver `README`, `docs/DESIGN-SYSTEM.md`, `docs/02`, `docs/03`, `docs/04`, `docs/PADROES`, `mock_server/README`. Confirmar no código/testes.

# 01 — Tema, Protótipo e Wireframes v4

> **Identidade minimalista v4.** Documento visual navegável: [`wireframes.html`](wireframes.html) (14 telas, estados, regras de marca e tokens). Plano de mudança: [`PLANO-MUDANCA-V4.md`](PLANO-MUDANCA-V4.md).

## 1. Tema: CUCO — Gestão de Escalas

Aplicativo para colaboradores em turno responderem três perguntas: **quando trabalho**, **onde** e **confirmo ou troco**. O cuco minimalista com linhas de asa laranja comunica movimento e pontualidade.

### Regra de marca central (v4)
- **Logo completa** (pássaro + wordmark): **somente na splash**.
- **Demais telas:** somente o nome **CUCO**, com tipografia arredondada, peso forte e espaçamento discreto.
- Nunca exibir o pássaro isolado em cabeçalhos, login, navegação ou estados internos.

### Paleta

| Papel | Hex | Uso |
|---|---|---|
| `primary` | `#0B1B3D` | Logo, botões, texto, fundo da splash |
| `accent` | `#FF7A00` | Bico, linhas de asa, destaques, badges (texto sempre navy) |
| `warning text` | `#8A4306` | Texto laranja sobre branco (contraste 6:1) |
| `confirmed` | `#1F7A52` | Escala confirmada |
| `danger` | `#B42E2E` | Cancelada / erros |
| `muted` | `#5B6475` | Texto secundário |
| `background` | `#F4F6FA` | Fundo das telas |

 Tipografia: 40/700 para o dia do turno, 26/700 para títulos, 15–18/700 para cards, 14/400 para corpo (mínimo 12), grid 4pt, raio card 16dp, raio folha/sheet 28dp, alvo de toque ≥44dp, ícones 20dp sem emoji.

## 2. Fluxo (14 telas)

```mermaid
flowchart LR
  A[Splash · logo completa] -->|≥1,5s| B[Login]
  B --> C[Esqueci a senha]
  B -->|sucesso| D[Início]
  D --> E[Calendário]
  D --> F[Minhas escalas]
  D --> G[Notificações]
  D --> H[Detalhe da escala]
  H --> I[Registro de ponto]
  H --> J[Solicitar troca]
  D --> K[Trocas]
  D --> L[Perfil]
  L --> M[Sair da conta]
```

## 3. Telas (resumo)

| # | Tela | Conteúdo principal |
|---|---|---|
| 01 | Splash | Logo completa flutuando, "Gestão de escalas", barra de progresso |
| 02 | Login | Wordmark CUCO, campos com rótulo visível, "Esqueci minha senha" |
| 03 | Recuperar senha | E-mail + mensagem neutra de envio |
| 04 | Link enviado | Confirmação e reenvio |
| 05 | Início | Próximo turno/Em turno, atalhos (Trocar, Calendário, Ponto), stat bar, 4 abas |
| 06 | Calendário | Visão mensal com pontos por status; toque no dia mostra escalas |
| 07 | Minhas escalas | Filtros (Todas, Confirmadas, Pendentes, Trocas), agrupamento por semana |
| 08 | Notificações | Avisos de escala e troca, badge de não lidas |
| 09 | Detalhe confirmada | Ticket do turno, "Escala confirmada" desabilitado, Trocar/Ponto |
| 10 | Detalhe pendente | Confirmação ativa até 48h antes, "Solicitar troca" |
| 11 | Registro de ponto | Relógio do servidor, pausa e saída |
| 12 | Solicitar troca | Folha inferior com colega disponível e motivo |
| 13 | Trocas | Acompanhamento em 5 etapas, cancelar pendente |
| 14 | Perfil | Preferências, LGPD, ajuda, saída com confirmação |

## 4. Estados

Carregamento com **skeleton** na forma do conteúdo · vazio com ação ("Ver todas as escalas") · erro com linguagem humana e "Tentar novamente" · offline com dados em cache e aviso · sucesso com **toast** não bloqueante (4s).

## 5. Acessibilidade e movimento

- Contraste AA (texto ≥ 4,5:1); verde 5,3:1, vermelho 6,2:1, navy sobre laranja 6,5:1.
- Rótulos visíveis nos campos, `aria-label` equivalente via `Semantics`, erros junto ao campo e `liveRegion`.
- Com "reduzir animações" ativo, tudo fica estático (`isFloating: false` na splash).
- validado em 320×480 e 360×800.
