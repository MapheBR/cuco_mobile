# Teste manual — CUCO (roteiro do professor)

**Executado em:** 02/12/2026 · **Ambiente:** Windows 10 Home, Flutter 3.47.3 / Dart 3.13.3, Chrome 158, MockServer Node puro na porta 3000.

## Preparação (obrigatória)

```sh
cd mock_server
npm start          # deixar esta janela aberta
```

Em outro terminal, na raiz do projeto:

```sh
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:3000/api/v1
```

Credenciais: `ana@cuco.com.br` / `cuco123`. O app abre na splash (2,2 s) e vai ao login.

> Resultado de cada fluxo abaixo foi **observado na execução real** deste roteiro. Onde houve ressalva, ela está registrada.

---

## Fluxo 1 — Login

| Campo | Conteúdo |
|---|---|
| Passos | Abrir `http://localhost:8080/#/login` → preencher e-mail e senha → tocar em **Entrar** |
| Esperado | Navegar para `/main` e mostrar "Olá, Ana" |
| Observado | URL `http://localhost:8080/#/main`, saudação "Olá, Ana", sino, hero e atalhos presentes |
| Resultado | **OK** |

## Fluxo 2 — Persistência de sessão (Chrome)

| Campo | Conteúdo |
|---|---|
| Passos | Com a sessão do fluxo 1 ativa, **fechar a aba** do Chrome → abrir uma nova aba em `http://localhost:8080/#/main` |
| Esperado | Abrir direto na Home, sem splash e sem login |
| Observado | Nova aba abriu em `#/main` com "Olá, Ana" e o estado do dia; nenhum formulário de login apareceu |
| Resultado | **OK** |
| Evidência | Aba antiga fechada via `browser.tabs.close`; nova aba `tab_ccc2f8bb…` com screenshot da Home |

## Fluxo 3 — Recuperar senha e "Link enviado"

| Campo | Conteúdo |
|---|---|
| Passos | Sair da conta → **Esqueci minha senha** → informar `ana@cuco.com.br` → **Enviar link** |
| Esperado | Tela neutra "Verifique seu e-mail", sem revelar se a conta existe; reenvio desabilitado com contagem regressiva |
| Observado | "Verifique seu e-mail", texto "Se houver uma conta para ana@cuco.com.br, o link chega em alguns minutos.", botão "Reenviar em 0:44" desabilitado, botão "Voltar ao login" |
| Resultado | **OK (com ressalva visual)** — o título "Recuperar senha" aparece duplicado (app bar da cena + app bar da `LinkSentView`) |
| Evidência | screenshot `f0131d05-b64e-4084-a467-3ddc18c707f0` |

## Fluxo 4 — Home

| Campo | Conteúdo |
|---|---|
| Passos | Após o login, observar saudação, hero "Próximo turno", três atalhos, stat strip e timeline |
| Esperado | Dados vindos do MockServer; nenhum card idêntico empilhado; barra inferior fixa |
| Observado | "Olá, Ana", data "quarta, 2 de dezembro", hero com turno de 02/12, atalhos Trocar/Calendário/Ponto, `6 escalas / 3 confirmadas / 40h`, timeline com 6 itens, barra inferior estável |
| Resultado | **OK** |

## Fluxo 5 — Registrar saída na Home

| Campo | Conteúdo |
|---|---|
| Passos | Com o card "Em turno" visível, tocar em **Registrar saída** |
| Esperado | `POST /attendance/clock {action:'exit'}`, feedback visual e mudança do hero para "Próximo turno" |
| Observado | Toast "Saída registrada às 09:21.", permaneceu em `#/main`, hero virou "Próximo turno" |
| Resultado | **OK** |
| Evidência | `GET /api/v1/attendance/today` antes `exit:null` → depois `exit:"09:21"` (verificação em Fase 3); screenshot `1d2b42b4…` |

## Fluxo 6 — Escalas com filtro

| Campo | Conteúdo |
|---|---|
| Passos | Tab **Escalas** → tocar em **Confirmadas** |
| Esperado | Lista contendo apenas escalas confirmadas |
| Observado | 3 itens, todos com selo "Confirmada"; chips atualizaram (Confirmadas marcado) |
| Resultado | **OK** |
| Evidência | snapshot `@e40022 [checkbox] "Confirmadas" checked=true`; screenshot `c3f077e6…` |

## Fluxo 7 — Trocas / "Solicitar troca"

| Campo | Conteúdo |
|---|---|
| Passos | Tab **Trocas** → FAB **Solicitar troca** |
| Esperado | Nenhum candidato fictício como "disponível"; texto claro quando não há colegas |
| Observado | Sheet com: "Solicitar troca" / "Escolha quem pode cobrir seu turno." / **"Nenhum colega disponível para cobrir seu turno."** / "Enviar solicitação" desabilitado. Nenhum nome de colega aparece como candidato |
| Resultado | **OK** |
| Observação | A lista de trocas abaixo do sheet mostra `Para Carlos Mendes` — dado semeado pelo MockServer (`GET /swaps`), não um candidato da sheet |

## Fluxo 8 — Notificações

| Campo | Conteúdo |
|---|---|
| Passos | Sino na Home → **Marcar lidas** → voltar → observar sino |
| Esperado | Indicadores de não lidas removidos e sino atualizado para 0 |
| Observado | Marcador "Marcar lidas" desabilitado após a ação; sino passou de "2 não lidas" para "0 não lidas" ao voltar à Home (sincronização entre abas) |
| Resultado | **OK** |

## Fluxo 9 — Perfil e logout

| Campo | Conteúdo |
|---|---|
| Passos | Tab **Perfil** → alternar "Lembrar escala na véspera" → **Sair da conta** → confirmar **Sair** |
| Esperado | Switch muda e persiste no servidor; logout volta ao login |
| Observado | Switch passou `checked=true → false`; diálogo "Sair da conta?" apareceu; após confirmar, URL `#/login` |
| Resultado | **OK** |

---

## Resumo da execução

| # | Fluxo | Resultado |
|---|---|---|
| 1 | Login | OK |
| 2 | Persistência (fechar/reabrir aba) | OK |
| 3 | Recuperar senha / Link enviado | OK (ressalva: título duplicado) |
| 4 | Home | OK |
| 5 | Registrar saída | OK |
| 6 | Escalas com filtro | OK |
| 7 | Trocas / sheet | OK |
| 8 | Notificações | OK |
| 9 | Perfil e logout | OK |

**Falha funcional encontrada:** nenhuma. **Ressalva visual:** título duplicado na tela "Link enviado".

**Não executado neste ambiente:** emulador Android e simulador iOS (nenhum dispositivo conectado); o manifest já declara `INTERNET` e `usesCleartextTraffic` e a base URL por plataforma tem teste unitário — item classificado como **Implementado, não testado** no Android.
