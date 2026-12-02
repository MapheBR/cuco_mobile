# 04 — Arquitetura MVVM

O projeto segue o padrão adotado em aula: **View → ViewModel → Service → MockServer**, com injeção de dependências via construtor e uma `Factory` por cena.

## Camadas

```
lib/
├── main.dart                 # CucoApp (MaterialApp com AppTheme)
├── core/
│   ├── config/app_config.dart        # base URL via --dart-define
│   └── network/
│       ├── api_client.dart           # wrapper HTTP (http package)
│       └── api_exception.dart        # erro tipado com status + code
├── data/
│   ├── models/                       # DTOs imutáveis (fromJson/toJson)
│   │   ├── user.dart
│   │   ├── auth_response.dart
│   │   ├── shift.dart
│   │   └── shift_summary.dart
│   └── services/                     # abstração + implementação HTTP
│       ├── auth_service.dart
│       └── shift_service.dart
└── scenes/
    ├── login/                        # login_view / _view_model / _coordinator / _factory / server_login
    ├── home/
    ├── shift_detail/
    └── profile/
```

## Responsabilidades

| Camada | Faz | Não faz |
|---|---|---|
| **View** (`*_view.dart`) | Observa a ViewModel, compõe widgets do Design System, encaminha eventos | Calcular, validar regra de negócio, chamar HTTP |
| **ViewModel** (`*_view_model.dart`) | Estado (`isLoading`, `errorMessage`, dados), validações, ações, coordenação dos Services | Conhecer `BuildContext` ou widgets |
| **Model** (`data/models/`) | Serialização fiel ao contrato, imutabilidade (`final` + `copyWith`) | Fazer IO |
| **Service** (`data/services/`) | HTTP, tratamento de status codes, conversão para Models | Conhecer telas |
| **Coordinator** | Navegação entre cenas (extraído da View) | Conhecer ViewModels |
| **Factory** | Montar a cena com as dependências injetadas | Ter lógica de UI |

## Reatividade

`ViewModel extends ChangeNotifier`. A View usa `AnimatedBuilder`/`ListenableBuilder` para reconstruir quando `notifyListeners()` é chamado. Não há pacote de estado externo — o mecanismo é o mesmo do `test/scenes/login/` da aula.

## Fluxo de dados

```mermaid
sequenceDiagram
    participant U as Usuário
    participant V as View (Scene)
    participant VM as ViewModel
    participant S as Service
    participant M as MockServer

    U->>V: toca "Entrar"
    V->>VM: onEmailChanged / onPasswordChanged / submit
    VM->>VM: valida campos + isLoading = true + notifyListeners()
    VM->>S: login(email, password)
    S->>M: POST /api/v1/auth/login
    M-->>S: 200 { token, user } ou 401 { error }
    S-->>VM: AuthResponse ou ApiException
    VM->>VM: isLoading = false + estado (sucesso/erro) + notifyListeners()
    V-->>U: renderizaloading, erro ou navega via Coordinator
```

## Injeção de dependências

Cada cena expõe uma Factory estática — padrão idêntico ao `LoginFactory.make()` da aula:

```dart
abstract final class HomeFactory {
  static Widget make({required AppSession session}) {
    final client = ApiClient(baseUrl: AppConfig.baseUrl, token: session.token);
    final viewModel = HomeViewModel(
      shiftService: HttpShiftService(client),
      authService: HttpAuthService(client),
      user: session.user,
      coordinator: const DefaultHomeCoordinator(),
      notifications: NotificationService(client),
      attendance: AttendanceService(client),
    );
    return HomeView(viewModel: viewModel);
  }
}
```

> Nomes reais do projeto: `AppSession` (não `AuthSession`), `DefaultHomeCoordinator` (não `AppCoordinator`), `ApiClient` centraliza Bearer/timeout/erros, e as rotas autenticadas são protegidas por `_protected()` em `lib/main.dart`. As quatro abas vivem em `MainShell` com `IndexedStack`.```

A ViewModel recebe **interfaces** (`ShiftService`, `AuthService`), o que permite testá-la com fakes — sem rede e sem `mockito`.

## Convenções de código

- `snake_case` para arquivos e campos Dart; `PascalCase` para classes.
- `const` construtores sempre que possível; `final` nos campos.
- Funções pequenas, uma responsabilidade por arquivo.
- Valores de cor/espaço/tempo vêm dos tokens do Design System — nunca hardcoded nas Views.
- Models e ViewModels não usam `BuildContext`.

## Testes

- **Unitários:** `test/viewmodels/` e `test/services/` — ViewModels com fakes das interfaces de Service.
- **Widget:** `test/scenes/` — segue o padrão `test/scenes/login/login_view_test.dart`.
- **Design System:** `packages/design_system/test/` com o helper `wrap()`.
- Cobertura alvo: 80%+; comandos em `README.md`.
