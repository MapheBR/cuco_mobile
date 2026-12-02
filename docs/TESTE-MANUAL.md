# Teste manual — CUCO (roteiro do professor)

**Executado em:** 02/12/2026 — Fase 4.1 (fechamento) · **Ambiente:** Windows 10 Home, Flutter 3.47.3 / Dart 3.13.3, Chrome 158, MockServer Node puro na porta 3000.

> Todos os fluxos abaixo foram **executados nesta fase**. OK só é usado quando o passo foi executado e observado aqui.

## Preparação

```sh
cd mock_server && npm start
```

```sh
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:3000/api/v1
```

Credenciais: `ana@cuco.com.br` / `cuco123`.

---

## 1. Login

- **Passo executado:** abrir `#/login`, preencher e-mail/senha, tocar em **Entrar** (quando o campo de senha não registra na primeira tentativa, preencher novamente e tocar em Entrar).
- **Esperado:** navegar para `/main`.
- **Observado:** URL `http://localhost:8080/#/main`, saudação "Olá, Ana".
- **Resultado:** **OK**

## 2. Persistência — Chrome fechado por completo

- **Passo executado:** com sessão ativa, fechar **todas** as abas do Chrome (`browser.tabs.list` → `tabs.close` em cada uma; restaram 0) e encerrar os 30 processos `chrome.exe` (`Stop-Process -Force`). Em seguida abrir nova aba em `http://localhost:8080/#/main`.
- **Esperado:** abrir direto na Home, sem splash e sem login.
- **Observado:** nova aba `tab_8b789d2c…` abriu em `#/main` com "Olá, Ana", sino, hero e escalas — nenhum formulário de login.
- **Onde o token é armazenado no Web:** `flutter_secure_storage` 2.1.x usa `window.localStorage` (ou `sessionStorage` se `useSessionStorage=true`), com valor cifrado por **AES-GCM 256 via WebCrypto**; chave pública em base64 no storage, JWT nunca em claro. `shared_preferences` guarda apenas o último e-mail.
- **Resultado:** **OK**

## 3. Recuperar senha / "Link enviado"

- **Passo executado:** após logout, tocar em **Esqueci minha senha**, preencher `ana@cuco.com.br`, tocar em **Enviar link**.
- **Esperado:** mensagem neutra e tela própria com reenvio regressivo.
- **Observado:** "Verifique seu e-mail", "Se houver uma conta para ana@cuco.com.br, o link chega em alguns minutos.", "Reenviar em 0:44" desabilitado e "Voltar ao login". Título "Recuperar senha" aparece **uma única vez** (correção da Fase 4.1).
- **Resultado:** **OK**

## 4. Home

- **Passo executado:** observar a Home após login.
- **Esperado:** saudação, hero, atalhos, métricas, timeline e barra inferior fixa.
- **Observado:** "Olá, Ana", "quarta, 2 de dezembro", hero "Próximo turno" (ou "Em turno" com entrada aberta), atalhos Trocar/Calendário/Ponto, `6 escalas / 3 confirmadas / 40h`, timeline com 6 itens e barra inferior estável.
- **Resultado:** **OK**

## 5. Registrar saída na Home

- **Passo executado:** com "Em turno" visível, tocar em **Registrar saída**.
- **Esperado:** POST ao MockServer, toast e hero voltando a "Próximo turno".
- **Observado:** toast "Saída registrada às 09:41."; hero passou a "Próximo turno"; permaneceu em `#/main`.
- **Resultado:** **OK**

## 6. Escalas com filtro

- **Passo executado:** tab **Escalas** → tocar em **Confirmadas**.
- **Esperado:** apenas escalas confirmadas.
- **Observado:** 3 itens, todos "Confirmada"; chip Confirmadas marcado.
- **Resultado:** **OK**

## 7. Trocas / solicitar troca

- **Passo executado:** tab **Trocas** → FAB **Solicitar troca**.
- **Esperado:** nenhum candidato fictício como disponível.
- **Observado:** sheet exibiu "Solicitar troca", "Escolha quem pode cobrir seu turno.", **"Nenhum colega disponível para cobrir seu turno."** e botão "Enviar solicitação" desabilitado. Nenhum nome de colega aparece como candidato. A lista "Ativas" estava vazia porque o MockServer continha apenas a troca `accepted` no histórico.
- **Resultado:** **OK**

## 8. Notificações

- **Passo executado:** sino na Home → **Marcar lidas**.
- **Esperado:** indicadores removidos.
- **Observado:** "Marcar lidas" desabilitado; sino passou a "0 não lidas" (já estava 0 nesta execução).
- **Resultado:** **OK**

## 9. Perfil e logout

- **Passo executado:** tab **Perfil** → alternar "Lembrar escala na véspera" → **Sair da conta** → confirmar **Sair**.
- **Esperado:** switch muda; logout retorna ao login.
- **Observado:** switch `checked=true → false`; diálogo "Sair da conta?"; após confirmar, URL `#/login`.
- **Resultado:** **OK**

## Resumo

| # | Fluxo | Resultado |
|---|---|---|
| 1 | Login | OK |
| 2 | Persistência com Chrome fechado | OK |
| 3 | Recuperar senha / Link enviado | OK |
| 4 | Home | OK |
| 5 | Registrar saída | OK |
| 6 | Escalas com filtro | OK |
| 7 | Trocas / sheet | OK |
| 8 | Notificações | OK |
| 9 | Perfil e logout | OK |

**Falhas funcionais:** nenhuma. **Ressalva:** atalho "Trocar" agora seleciona aba existente (A3 Home); o caminho "Detalhe da escala → Trocar" ainda empilha rota e foi reportado para aprovação. **Não testado:** emulador Android/iOS (nenhum dispositivo conectado).
