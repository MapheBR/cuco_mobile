> **Wireframes históricos; não são referência atual.** Estado real `docs/DESIGN-SYSTEM.md`, `docs/03`, `docs/04`, `docs/PADROES`, `README`. `CucoToast` sem 4 s; `showCucoSignOutSheet`; admin atual `docs/04`.

# Wireframes — CUCO

Índice dos wireframes e mapeamento para a implementação. Use este documento para responder "onde está a tela X?" e "o que ainda é só desenho?".

---

## 1. Arquivos

| Arquivo | Versão | Papel |
|---|---|---|
| [`wireframes.html`](wireframes.html) | v4 (14 telas) | Wireframe de referência adotado na reforma visual atual |
| [`wireframes-v6.html`](wireframes-v6.html) | v6 (22 telas/estados) | Especificação profissional ampliada: estados de erro, offline, sheets e padrões de experiência |
| [`cuco-wireframes-v2.html`](cuco-wireframes-v2.html) | v2 | Legado histórico — não usar como referência |
| [`PLANO-MUDANCA-V4.md`](PLANO-MUDANCA-V4.md) | — | Plano de intenção da mudança v4 (nem tudo foi implementado) |

Abra em qualquer navegador:

```sh
start docs/wireframes.html
start docs/wireframes-v6.html
```

Layout mobile de referência: **360 × 800 dp**.

---

## 2. Inventário v6 (22 telas e estados)

| # | Tela | Estado / foco |
|---|---|---|
| 01 | Splash | Logo completa animada, carregando |
| 01b | Splash estático | `reduzir animações` ativo |
| 02 | Login | Formulário primeiro |
| 02b | Login com erro | Mensagem junto ao campo, aviso após 5 tentativas |
| 03 | Recuperar senha | Envio de link |
| 04 | Link enviado | Confirmação neutra |
| 05 | Início | Próximo turno, atalhos, timeline |
| 06 | Calendário | Visão mensal com marcadores por status |
| 07 | Escalas | Lista com filtros e agrupamento por semana |
| 08 | Notificações | Avisos de escala e troca |
| 09 | Detalhe (confirmada) | Ticket do turno com barra de horas |
| 10 | Detalhe (pendente) | Ação primária "Confirmar"; não há regra de 48 h |
| 11 | Registro de ponto | Entrada, pausa, saída e horas trabalhadas |
| 12 | Solicitar troca | Folha inferior com candidatos disponíveis |
| 13 | Trocas | Acompanhamento em cinco etapas |
| 14 | Perfil | Ajustes e saída |
| 15 | Sair da conta | Confirmação antes de sair |
| — | Offline | Sem conexão, dados de 09:12, troca indisponível |
| — | Sucesso | Toast após confirmar (não bloqueia; sem timer automático em `CucoToast`) |
| — | Marca | Assinatura oficial: pássaro + `cuco` |
| — | Tokens | Paleta, escala tipográfica, grid, raio e movimento |
| — | Padrões | Marca, hierarquia, ações, estados, leitura, toque |

---

## 3. Mapa tela → implementação

Status segundo a auditoria em [`ANALISE-ECC-PROTOTIPO.md`](ANALISE-ECC-PROTOTIPO.md): **real** (API), **misto** (API + dados locais) ou **fake** (somente ViewModel).

| # | Tela | Arquivo no app | Status |
|---|---|---|---|
| 01 | Splash | `lib/scenes/splash/splash_view.dart` | **Real** — animação + decisão por sessão |
| 01b | Splash estático | `packages/design_system/lib/src/components/cuco_splash.dart` | Real — `MediaQuery.disableAnimationsOf` |
| 02 | Login | `lib/scenes/login/login_view.dart` | **Real** — `POST /auth/login` |
| 02b | Login com erro | `login_view_model.dart` + `AppTextField.errorText` | **Real** (mensagem genérica + bloqueio após 5 tentativas) |
| 03 | Recuperar senha | `lib/scenes/forgot_password/` | **Real** — `POST /auth/forgot-password` |
| 04 | Link enviado | `lib/scenes/forgot_password/link_sent_view.dart` | **Real** — tela própria com reenvio em 45 s |
| 05 | Início | `lib/scenes/home/home_view.dart` | **Real** — lista/resumo, sino e ponto vivos |
| 06 | Calendário | `lib/scenes/calendar/` | **Real** — marcadores vindos da API, card abre detalhe |
| 07 | Escalas | `lib/scenes/shifts/` | **Real** — lista da API com filtros |
| 08 | Notificações | `lib/scenes/notifications/` | **Real** — lista e "marcar lidas" na API |
| 09 | Detalhe (confirmada) | `lib/scenes/shift_detail/` | Misto — `Shift` por argumento; progresso calculado |
| 10 | Detalhe (pendente) | `shift_detail_view.dart` | Misto — confirmação real; regra de 48 h ausente |
| 11 | Registro de ponto | `lib/scenes/attendance/` | **Real** — entrada/pausa/saída no servidor |
| 12 | Solicitar troca | `packages/.../swap_request_sheet.dart` | **Real** — `POST /swaps` |
| 13 | Trocas | `lib/scenes/swaps/` | **Real** — consulta, criação e cancelamento |
| 14 | Perfil | `lib/scenes/profile/` | **Real** — usuário da sessão e preferências persistidas |
| 15 | Sair da conta | `lib/scenes/profile/` + `showCucoConfirmSheet`/`showCucoSignOutSheet` | **Real** — `POST /auth/logout` |
| — | Offline | `StateView.error` na Home | Parcial — erro tratado, sem cache |
| — | Sucesso (toast) | `CucoToast` | Visual com `AppEntrance`; auto-dismiss ainda ausente |

---

## 4. Regras visuais extraídas dos wireframes

| Regra | Aplicação no código |
|---|---|
| Logo completa em destaque na abertura/login, compacta nos cabeçalhos | `CucoLogoImage` + `CucoWordmark` (assets oficiais) |
| Não repetir a palavra CUCO ao lado da logo | Barrel expõe componentes separados |
| Azul `#0B1B3D` e laranja `#FF7A00` | `AppColors.light` |
| Texto sobre laranja sempre navy | `onAccent` do tema |
| Ação principal laranja; secundária contorno/texto; destrutiva vermelho | `AppButton` variants + `cancelled` |
| Alvos ≥ 44 dp, ícones 20 dp, sem emoji | Nav bar 64 dp, `SectionHeader` com `TextButton` |
| Feedback `AppDurations.fast` 120 ms e `AppDurations.normal` 220 ms; `CucoToast` sem timer automático | `AppDurations`, `CucoToast` |
| Reduzir animações desliga todo movimento | `CucoLockupFloat`, `CucoSplash` |
| Nav bar **fixa**, sem animação; só o conteúdo muda | `MainShell` + `IndexedStack` + `AppNavigationBar` estática |

---

## 5. Manutenção

1. Nova tela no wireframe → adicionar linha na tabela 3 com o caminho do arquivo e o status real.
2. Tela deixou de ser fake → atualizar status e o documento de análise.
3. Mudança de identidade → atualizar `DESIGN-SYSTEM.md` **e** os dois HTMLs.
4. Nunca editar o HTML gerado à mão para mudar conteúdo funcional: ele é especificação, não código.
