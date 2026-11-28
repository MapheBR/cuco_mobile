# Padrões do projeto — CUCO

Referência de arquitetura, convenções e fluxo de trabalho. Vale para o app Flutter, o pacote de design system e o MockServer.

---

## 1. Stack

| Camada | Tecnologia |
|---|---|
| App | Flutter 3.x / Dart 3.13+, Material 3 |
| Design system | Pacote local `packages/design_system` |
| Backend de teste | MockServer Node puro, porta 3000 |
| Navegação | Navigator 1.0 com `GlobalKey` compartilhada + casca persistente |
| Testes | `flutter_test` (unit + widget), Playwright reservado para E2E web |

---

## 2. Arquitetura MVVM

Cada cena segue o trio **View · ViewModel · Coordinator**, montado por uma **Factory**.

```mermaid
graph LR
  F[Factory] -->|injeta| VM[ViewModel ChangeNotifier]
  F -->|injeta| C[Coordinator]
  VM --> C
  C --> N[AppNavigator / rotas]
  VM -->|notifyListeners| V[View]
  V -->|eventos do usuário| VM
  VM --> S[Service HTTP]
  S --> API[MockServer]
```

### papéis

| Papel | Responsabilidade | Não faz |
|---|---|---|
| **View** | Renderizar estado e repassar eventos | Calcular regras, formatar dados, navegar sozinha |
| **ViewModel** | Estado, regras de apresentação e ações | Conhecer `BuildContext`, construir DTOs na View |
| **Coordinator** | Navegação e saídas da cena | Conter lógica de negócio |
| **Factory** | Injetar dependências (services + coordinator) | Renderizar UI |
| **Service** | Comunicação HTTP e parse de erro | Saber rotas ou widgets |

Exemplo:

```dart
abstract interface class ShiftsCoordinator {
  void openShiftDetail(Shift shift);
}

class ShiftsViewModel extends ChangeNotifier {
  ShiftsViewModel({required this.coordinator});
  final ShiftsCoordinator coordinator;

  void openShift(Shift shift) => coordinator.openShiftDetail(shift);
}
```

### Navegação entre abas

As quatro abas principais vivem em `MainShell` (`IndexedStack` + barra estática). A troca só altera um índice: **nenhuma rota é empurrada, nenhuma tela é recriada**. Telas de fluxo secundário (calendário, notificações, ponto, detalhe) usam `pushNamed` e voltam com `pop`.

---

## 3. Estrutura de pastas

```
lib/
├── main.dart                 # MaterialApp, tema claro, rotas
├── core/config/              # AppConfig.baseUrl (dart-define)
├── core/network/             # ApiClient + ApiException
├── data/models/              # User, AuthResponse, Shift, ShiftPage, ShiftSummary
├── data/services/            # HttpAuthService, HttpShiftService
├── scenes/<nome>/
│   ├── <nome>_view.dart
│   ├── <nome>_view_model.dart
│   ├── <nome>_coordinator.dart
│   └── <nome>_factory.dart
├── shared/                   # sessão, navigator, formatadores, MainShell, nav bar
packages/design_system/
├── assets/brand/             # arte oficial CUCO
├── lib/src/tokens/           # cores, tipografia, espaçamento, raios, durações
├── lib/src/theme/            # AppTheme + AppSemanticColors
├── lib/src/components/
├── test/                     # testes do pacote
└── example/                  # galeria
test/
├── unit/ / models/ / services/ / viewmodels/
├── scenes/                   # testes de widget
└── fakes.dart                # dublês compartilhados
mock_server/server.js
docs/
```

---

## 4. Convenções de código

| Item | Regra |
|---|---|
| Dart | snake_case para identificadores; `const` sempre que possível; type hints obrigatórios |
| Funções | pequenas (< 50 linhas); early returns em vez de aninhamento profundo |
| Imutabilidade | nunca mutar objetos; usar `copyWith` e listas não modificáveis |
| Widgets | componentes funcionais/`StatelessWidget` por padrão; `StatefulWidget` só com estado real e `dispose` |
| Nomes de domínio | português do Brasil (ex.: `Próximo turno`, `Escalas`) |
| Cores | somente tokens (`AppColors`, `context.semanticColors`) — zero literais na View |
| Datas/horas | formatadas no ViewModel via `ShiftFormatter`, entregues como `String` |
| Erros | `ApiException` tipada; mensagens amigáveis; nunca expor stack trace |

---

## 5. Testes

Regras obrigatórias (ver `AGENTS.md` e `CONTRIBUTING.md`):

1. **TDD:** escrever o teste, ver falhar (RED), implementar o mínimo (GREEN), refatorar.
2. **Cobertura mínima:** 80% no código novo.
3. **Arquivos:** `test/unit/`, `test/integration/`, `test/scenes/`; E2E em `tests/e2e/`.
4. **Gate:** `flutter analyze` sem issues + testes verdes antes de commitar.

Comandos:

```sh
cd backend-equivalente            # neste repo: raiz do app
flutter analyze
flutter test
cd packages/design_system && flutter test
```

### Convenção de teste de widget

```dart
testWidgets('CucoLogoImage usa a arte oficial', (tester) async {
  await tester.pumpWidget(wrap(const CucoLogoImage(width: 200)));
  expect(
    (tester.widget<Image>(find.byType(Image)).image as AssetImage).assetName,
    CucoBrandAssets.logoOnDark,
  );
});
```

Use `find.byKey` com chaves estáveis (`home_notifications`, `swaps_request`, `shift_filter_confirmed`).

---

## 6. Segurança

- Nenhum secret hardcoded: `API_BASE_URL` entra por `--dart-define`.
- Token de sessão em memória (`appSession`), nunca em logs.
- Input validado no cliente com regras explícitas e no servidor com o mesmo contrato.
- Erros genéricos para credenciais (não revelar se o e-mail existe).
- Web: CSP restritivo em produção; cookies `HttpOnly`, `Secure`, `SameSite=Strict` se houver cookie.
- Antes de merge: `bandit`, `pip-audit`, `npm audit` quando aplicável; no Flutter, `flutter analyze` + testes + revisão de diff.

---

## 7. Git e entrega

- Commits em **conventional commits**: `feat:`, `fix:`, `refactor:`, `test:`, `chore:`, `docs:`.
- Branch `main` protegida: merge só via PR com CI verde.
- Ao final de cada sprint entregar: **resumo, o que falta, riscos abertos**.
- **Não iniciar o próximo sprint sem aprovação humana.**

---

## 8. Documentação

Padrão da skill `perfect-docs`:

1. Estrutura escaneável: títulos hierárquicos, tabelas e diagramas Mermaid.
2. Contrato de API completo: método, rota, headers, campos, request e responses (sucesso/erro).
3. Reprodutibilidade: qualquer pessoa deve conseguir clonar, subir o MockServer e rodar app + galeria sem configuração oculta.

Índice em [`README.md`](../README.md) e documentos numerados em `docs/`.

---

## 9. Checklist de PR

- [ ] Teste novo escrito antes do código (RED → GREEN registrado)
- [ ] `flutter analyze` limpo no app e no pacote
- [ ] Cobertura ≥ 80% no código novo
- [ ] Tokens do design system usados (sem cor literal)
- [ ] Acessibilidade: contraste, alvo ≥ 44 dp, reduce motion
- [ ] Sem secret, sem log de PII/token
- [ ] Documentação atualizada (este arquivo, design system ou API)
- [ ] Commit em conventional commits
