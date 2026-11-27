---
name: flutter-mvvm-architecture
description: Use esta skill ao desenvolver telas, lógica de apresentação e camadas de dados em lib/ seguindo o padrão MVVM adotado em aula.
---

## Padrões de Arquitetura MVVM em Flutter
1. **Consistência com o Repositório:** Inspecione `lib/` e `test/scenes/login/` antes de codar para replicar exatamente a organização de pastas, convenção de nomes e mecanismo de reatividade já usado no projeto (`ChangeNotifier`, injeção via construtor, `Factory`, `Coordinator`).
2. **Responsabilidades:**
   - `Model`: Entidades de domínio e DTOs imutáveis com serialização JSON.
   - `Service/Repository`: Abstração e implementação de acesso aos dados via HTTP apontando para o MockServer.
   - `ViewModel`: Orquestra estado da UI (`isLoading`, `errorMessage`, dados), validações e ações do usuário. Recebe Services via injeção de dependência.
   - `View (Scene)`: Apenas observa a ViewModel e compõe a interface com widgets do `packages/design_system`.
