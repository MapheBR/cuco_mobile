---
name: phased-delivery
description: Use esta skill para organizar e executar o projeto por etapas sequenciais, respeitando o cronograma e garantindo entregas completas por parte.
---

## Protocolo de Desenvolvimento por Partes
Toda entrega do projeto deve seguir esta ordem rigorosa:

### Fase 1: Fundação Visual e Contrato (Primeiro Passo)
1. Definir/validar tokens e tema no `packages/design_system`.
2. Documentar o protótipo e fluxo das telas em `docs/01-tema-e-prototipo.md`.
3. Implementar os componentes no `packages/design_system` e exibi-los no Sample App.
4. Documentar todos os endpoints (requests e responses) em `docs/03-api-contracts.md` e os componentes em `docs/02-design-system.md`.

### Fase 2: Backend Mock e Implementação das Telas (Segundo Passo)
1. Implementar o `mock_server/` funcional respeitando 100% dos contratos de `docs/03-api-contracts.md`.
2. Desenvolver Models, Services/Repositories e ViewModels em `lib/` seguindo MVVM.
3. Desenvolver as Views (Scenes) conectadas às ViewModels e utilizando os componentes do Design System.

### Fase 3: Testes, Auditoria e Versionamento
1. Escrever testes unitários (ViewModels) e testes de widget (Scenes).
2. Rodar `flutter analyze` e `flutter test`.
3. Atualizar `docs/04-arquitetura-mvvm.md` e `README.md`.
4. Preparar comandos para `git commit` e `git push` no GitHub.
