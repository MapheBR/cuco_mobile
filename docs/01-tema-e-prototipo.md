# 01 — Tema e Protótipo

## Tema escolhido: CUCO — Gestão de Escalas

O **CUCO** resolve um problema real: acompanhar escalas de trabalho sem planilhas espalhadas. O nome e a mascote (um cuco que "cantarola" o próximo turno) comunicam pontualidade e leveza. A logo fornecida — cuco azul-marinho com bico laranja e um relógio no peito — é a identidade visual do produto.

### Público-alvo
- Colaboradores que precisam saber **quando** e **onde** trabalham.
- Gestores que precisam visualizar e confirmar escalas da equipe.

## Identidade Visual

### Paleta (extraída da logo)

| Papel | Hex | Uso |
|---|---|---|
| `primary` — Azul-marinho | `#0B1B3D` | Cabeçalhos, botão principal, texto de destaque |
| `accent` — Laranja | `#F58220` | Bico do cuco, ações de atenção, chips de "pendente" |
| `onPrimary` | `#FFFFFF` | Texto sobre azul-marinho |
| `background` | `#F5F7FA` | Fundo das telas |
| `surface` | `#FFFFFF` | Cards, campos, barras de navegação |
| `onSurface` | `#141B2E` | Texto principal |
| `onSurfaceMuted` | `#667085` | Texto secundário |
| `outline` | `#DCE1E8` | Bordas e divisórias |
| `success` | `#2E9E6B` | Escala confirmada |
| `warning` | `#F58220` | Escala pendente |
| `error` | `#D64545` | Escala cancelada / mensagens de erro |

### Tipografia
Escala tipográfica do projeto, baseada na fonte da plataforma (sem dependência externa de fontes):

| Token | Tamanho | Peso | Uso |
|---|---|---|---|
| `displayLarge` | 40 | 700 | Números de resumo |
| `headlineMedium` | 28 | 700 | Títulos de tela |
| `titleLarge` | 22 | 600 | Títulos de card |
| `titleMedium` | 17 | 600 | Títulos de lista |
| `bodyMedium` | 15 | 400 | Texto corrido |
| `bodySmall` | 13 | 400 | Legendas |
| `labelSmall` | 11 | 600 | Rótulos em caixa alta |

### Espaçamentos, raios e movimento
- Grid de 4pt: `xxs=2`, `xs=4`, `sm=8`, `md=12`, `lg=16`, `xl=24`, `xxl=32`, `xxxl=48`.
- Raios: `sm=6`, `md=10`, `lg=16`, `pill=999`.
- Durações: `fast=120ms`, `normal=220ms`, `slow=400ms`.

## Protótipo de Navegação

```mermaid
flowchart LR
    A[Login] -->|sucesso| B[Home / Dashboard]
    B --> C[Detalhe da Escala]
    B --> D[Perfil]
    B -->|logout| A
```

> A reforma visual de 27/11 está detalhada em [`05-direcao-visual.md`](05-direcao-visual.md), com a direção editorial-operacional, o plano de tokens e a revisão contra defaults.

### Tela 1 — Login (reformulada)
- Palco **azul-marinho** com cuco **voando** em branco/laranja (animação contínua com batimento de asas e linhas de velocidade).
- Logo CUCO em branco sobre o navy.
- Sheet inferior claro com "Seu turno começa aqui.", campos de e-mail/senha e botão "Entrar".
- Erro de credenciais exibido em texto semântico dentro do sheet.

### Tela 2 — Home (Dashboard, reformulada)
- Saudação ao colaborador + data atual em sentence case.
- **Próximo turno** em destaque: dia grande, data, setor e horário (uma única superfície elevada).
- Stat strip com total / confirmadas / horas — sem cards aninhados.
- Filtro por status: **Todas | Confirmadas | Pendentes | Canceladas**.
- Lista em **timeline**: hora tabular à esquerda, marcador colorido por status e escala à direita.

### Tela 3 — Detalhe da Escala (reformulada)
- Dia grande e chip de status no topo, como um "ticket".
- Barra de horário entre início e fim com divisória fina.
- Duração, colaborador e observações em linhas com divisórias.
- Ação "Confirmar escala" disponível apenas quando `status == pending`.

### Tela 4 — Perfil (reformulado)
- Avatar em destaque, dados em linhas com divisórias finas e ação "Sair da conta".

## Referências de design
- Paleta extraída da logo institucional CUCO.
- Padrões de Material 3 com `ThemeData` customizado (sem estilos hardcoded nas telas).
- Componentes do Sample App servem como referência visual única para o app.
