> **LEGADO v3; não referência atual.** `docs/DESIGN-SYSTEM.md` + `docs/02` v4 + `docs/PADROES`. Paleta v3/`#F58220`, componentes antigos, comandos antigos não vencem código. Ver `README`, `docs/03`, `docs/04`. `docs/05` original permanece abaixo histórico.

# 05 — Direção Visual da Reforma (Frontend Design)

Aplica a skill `frontend-design` (anthropics/skills, listada em `ComposioHQ/awesome-claude-skills`) complementada por `frontend-design-direction` e `make-interfaces-feel-better`, **sem quebrar o MVVM nem o Design System isolado**.

## 1. Brief e direção escolhida

| Eixo | Decisão |
|---|---|
| Produto | CUCO — gestão de escalas de trabalho |
| Audiência | Colaboradores em turno, uso mobile, often one-handed, precisam escanear **quando**, **onde** e **confirmar** |
| Tom | Operacional, porém com personalidade de marca: **azul-marinho editorial + laranja de sinalização** |
| Detalhe memorável | **Timeline de turno**: o horário vira âncora gráfica (numerais tabulares grandes + linha vertical com marcadores), ecoando o relógio da logo |
| Restrições | Flutter/Dart, MVVM existente, Design System isolado, zero dependências novas, contraste AA, sem animação decorativa |

### Referências pesquisadas
- **Deputy / When I Work / Connecteam**: priorizam o "próximo turno" e uso de cor por status para leitura rápida.
- **Dribbble "Shift Management / Workforce Dashboard"**: hierarquia clara entre próximo turno, lista e ações.
- Regra extraída: em app operacional, o primeiro viewport deve mostrar o **trabalho real**, não marketing.

## 2. Tokens (paleta nomeada)

| Nome | Hex | Papel |
|---|---|---|
| `navy` | `#0B1B3D` | Base, superfície de destaque, texto sobre claro |
| `ink` | `#141B2E` | Texto principal |
| `orange` | `#F58220` | Acento da marca, sinal de atenção/pendente |
| `paper` | `#F5F7FA` | Fundo das telas |
| `white` | `#FFFFFF` | Superfícies |
| `muted` | `#667085` | Texto secundário |

Status: confirmada `#2E9E6B`, pendente `#F58220`, cancelada `#D64545`.

## 3. Tipografia

Uma família apenas (a fonte da plataforma, sem dependência externa), com escala intencional:
- `headlineMedium` 28/700 para saudação e próximo turno;
- `displayLarge` 40/700 para o número do dia e horas (tabulares);
- `titleMedium` 17/600 para títulos de escala;
- `bodyMedium` 15/400 para apoio;
- `labelSmall` 11/600 **sem caixa alta** para rótulos de dados.

Revisão contra o default: removi o padrão "ALL CAPS eyebrow" do `SectionHeader` e os "middle dots" (`·`) dos metadados — trocados por quebra de linha e rótulos explícitos.

## 4. Layout

### Login — `viewBox` conceitual
```
+--------------------------------+
| NAVY                           |
|        [cuco voando]           |
|        CUCO (branco)           |
|   Seu turno começa aqui.       |
+----------------------------+   |
| ( sheet branco )           |   |
|  E-mail                    |   |
|  Senha                     |   |
|  [ Entrar ]                |   |
+----------------------------+   |
```
Fundo navy com o cuco em branco/laranja é o único momento ousado; o formulário fica quieto e legível.

### Home
```
+-------------------------------+
| Olá, Ana            [logo]    |
| Quinta, 27 de novembro        |
|                               |
| [ PRÓXIMO TURNO ------------] |
|  28        Recepção           |
|  08:00     Confirmada         |
|                               |
|  6 escalas   3 conf.   48h    |  <- stat strip, sem card
|                               |
| Suas escalas                  |
| [Todas][Confirmadas][Pend...] |
|  08:00  | Recepção            |
|         | Turno da manhã      |
|  13:00  | Suporte             |
+-------------------------------+
```

### Detalhe
```
| < Detalhe da escala           |
| 28 NOV             [Confirmada]|
| 08:00 ———————— 16:00           |
| Recepção · Turno da manhã      |
| Colaborador: Ana Ribeiro       |
| Observações                    |
| [ Confirmar escala ]           |
```

### Perfil
Avatar em destaque, dados em lista com divisórias finas, ação "Sair da conta" discreta.

## 5. Princípios aplicados

1. **Primeiro viewport = trabalho real**: próximo turno e lista, não copy de marketing.
2. **Cor por status, não por decoração**: verde/laranja/vermelho carregam informação.
3. **Numerais tabulares** em horas e contadores.
4. **Raio concêntrico**: sheet externo 24, card interno 16; nunca card dentro de card.
5. **Hit area ≥ 44dp** em chips, botões e ícones de navegação.
6. **Motion só onde responde ao usuário**: confirmação e carregamento. O cuco voando é a exceção de marca, pedida explicitamente.

## 6. Revisão contra defaults (antes de codar)

| Default detectado | Correção |
|---|---|
| Cards idênticos com sombra cinza | Timeline com linha e marcadores; sombra única e sutil só no hero |
| ALL CAPS em todo rótulo | Rótulos em sentence case |
| `A · B · C` em meta string | Linhas separadas / rótulos nomeados |
| Grid centralizado genérico no login | Composição navy + sheet inferior |
| Gradiente decorativo | Nenhum; cor plana por papel |

## 7. Restrição de arquitetura

Nenhuma View recebe lógica nova: os dados do "próximo turno" e do resumo vêm de getters da ViewModel. Novos widgets visuais entram em `packages/design_system/` e são exportados pelo barrel; o Sample App ganha uma página "Reforma" com as variações.
