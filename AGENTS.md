# Diretrizes Globais de Engenharia — CUCO (Mobile II)

## Contexto do Projeto
Aplicação Flutter/Dart (`cuco`) de **gestão de escalas**, avaliada pelos seguintes critérios técnicos:
1. Arquitetura MVVM e padrões de código adotados em aula.
2. Design System isolado (`packages/design_system/`) com componentes e Sample App.
3. Funcionalidade completa, UI/UX e documentação de API (requests e responses).
4. Projeto 100% funcional e commitado no GitHub (incluindo o MockServer) até o prazo final (04/12).

## Fluxo Obrigatório de Desenvolvimento por Fases (NUNCA PULE ETAPAS)
- **Fase 1 (Primeiro Passo):** Definir o tema do app, prototipar o fluxo das telas, desenvolver os componentes + Sample App em `packages/design_system/` e escrever a documentação completa da API (requests e responses) em `docs/03-api-contracts.md`.
- **Fase 2 (Segundo Passo):** Implementar o `mock_server/` funcional baseado nos contratos documentados, desenvolver as telas (`scenes/`) em `lib/` no padrão MVVM usando os componentes do Design System, testar e fazer commit/push da etapa.
- **Fase 3 (Qualidade & Entrega):** Revisão completa de testes unitários e de widget, auditoria MVVM, atualização final de toda a documentação e commit/push final.

## Validação Obrigatória Antes de Concluir Qualquer Tarefa
- Execute `flutter analyze` e garanta 0 erros e 0 warnings.
- Execute `flutter test` (no app principal e no `packages/design_system`) e garanta 100% dos testes passando.
- Atualize a documentação correspondente em `docs/` e `README.md` sempre que criar ou alterar funcionalidades.
