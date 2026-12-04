> **PROPOSTA NAO IMPLEMENTADA.** Este documento registra apenas o plano proposto; os itens nao foram executados e nao fazem parte da entrega. **Documento histórico; não referência atual.** Estado real ver `README`, `docs/DESIGN-SYSTEM.md`, `docs/02`, `docs/03`, `docs/04`, `docs/PADROES`, `docs/TESTE-MANUAL`, `mock_server/README`. Confirmar no código/testes.

# Sprint 3 do Protótipo — Plano proposto

**Status:** proposta aguardando aprovação. Nenhum código deste plano foi executado além das antecipações explicitamente pedidas (item 1 e documentação manual no README), já commitadas em `1a577b3`.

**Base:** 95 testes app + 56 design system + 1 E2E, `flutter analyze` limpo. MockServer continua sendo o backend oficial.

---

## 0. Antecipações já entregues (a pedido)

| Item | Estado |
|---|---|
| 401 em chamada corrente | **Implementado**: `ApiClient.onUnauthorized` (exceto `/auth/login` e `/auth/forgot-password`), `SessionManager.clear()`, aviso global e retorno ao Login com "Sessão expirada, faça login novamente." Bootstrap com 401 também mostra o aviso. 5 testes novos (RED→GREEN). |
| Teste manual da persistência | **Documentado no README**: passo a passo para Chrome (F5) e emulador Android (`am force-stop` + `monkey`), verificação de que o JWT não aparece no storage em claro e teste do bloqueio por 5 tentativas. |

No Sprint 3, esses itens recebem apenas **validação final** (item 1) e **expansão para um guia dedicado** (item 4).

---

## 1. Interceptor global de API — validação final

Embora já implementado, o sprint fecha o risco com:

- [ ] Teste E2E de expiração: trocar o token salvo por um inválido, abrir a Home e confirmar retorno ao Login com o aviso.
- [ ] Prova de que chamadas concorrentes com 401 não disparam múltiplas navegações (guard por `appSession == null`).
- [ ] Verificação de que um 401 no login **não** dispara o handler (já testado em unit).
- [ ] `docs/03-api-contracts.md` registra o comportamento de 401 em todas as rotas autenticadas.

**Aceite:** nenhuma tela em branco, nenhum erro genérico e nenhum loop de redirecionamento quando o token expira.

---

## 2. Contador regressivo no bloqueio (v6)

**Hoje:** 5 falhas → 423 `too_many_attempts`, aviso genérico "aguarde alguns minutos".

**Plano:**

| Camada | Mudança |
|---|---|
| MockServer | Incluir `retryAfter: 60` no envelope de erro 423 (contrato atualizado) |
| `ApiException` | Expor `retryAfter` quando presente |
| `LoginViewModel` | `lockoutIn` (segundos), timer de 1 s, `canSubmit` falso até zerar; mensagem "Tente novamente em 45s" |
| `LoginView` | Texto do aviso com o contador; botão "Entrar" desabilitado |
| Testes | VM com timer controlado por `tester.pump`, view com texto correto, servidor com `retryAfter` |

**Aceite:** após a 5ª falha, o contador aparece e decrementa; ao chegar a 0, o submit volta a funcionar (respeitando a janela de 60 s do servidor).

---

## 3. Offline cache básico

Escopo deliberadamente pequeno, **sem nova dependência**: o próprio `shared_preferences` (já instalado) guarda o JSON das últimas escalas da Home.

| Camada | Mudança |
|---|---|
| `lib/data/services/shift_cache.dart` | Interface `ShiftCache` (`read`, `save`, `clear`) + implementação com `SharedPreferences`, com timestamp. Fake para testes. |
| `HomeViewModel` | `load()` tenta a API; em falha de rede, lê o cache, expõe `isOffline` e `cachedAt`; preserva a última lista. |
| `HomeView` | Faixa discreta: "Sem conexão. Mostrando dados de 09:12." (padrão v6), sem bloquear interação. |
| `Escalas` | Mesmo fallback de cache, se tempo permitir; calendário fica fora deste sprint. |
| Testes | API falha + cache cheio → lista visível e `isOffline == true`; cache vazio → `StateView.error`; cache nunca guarda token. |

**Regras:** imutabilidade (`copyWith`/listas não modificáveis), dado com timestamp, expiração simples (ex.: 24 h), nenhum PII ou secret no cache além do próprio payload de escalas.

**Aceite:** desligar o MockServer com a Home aberta, recarregar → escalas aparecem com aviso offline; religar e dar pull-to-refresh → volta ao dado fresco.

---

## 4. Documentação de teste manual para o professor

- [ ] Criar `docs/TESTE-MANUAL.md` com roteiro completo: subir MockServer, rodar no Chrome e no emulador, credenciais, fluxos (login, escalas, ponto, trocas, notificações, perfil), persistência (F5/force-stop), expiração forçada de token, bloqueio e offline.
- [ ] Checklist de aceite com o que observar em cada passo.
- [ ] README linka o guia; manter o passo a passo resumido já escrito.
- [ ] `docs/WIREFRAMES.md` e `docs/03-api-contracts.md` refletem contador e cache.

---

## 5. Ordem de execução e verificação

```
1 → 2 → 3 → 4 → verificação final
```

TDD em cada item: escrever teste, ver falhar (RED), implementar (GREEN), refatorar. Ao final:

```
flutter analyze (app + design system) → 0 issues
flutter test (app)                    → verde
flutter test (design system)          → verde
E2E Login → Home → Ponto              → verde
```

**Riscos:** timer de lockout pode divergir do relógio do servidor (usar `retryAfter` como fonte); cache com dados antigos pode confundir (timestamp sempre visível); novo teste E2E de expiração depende de manipular storage do `flutter-tester` (injeção de storage fake — já suportada em `main()`).

**Gate:** aguardando aprovação. Ao final do Sprint 3, entregar resumo, o que falta e riscos abertos, e parar antes de qualquer sprint adicional.
