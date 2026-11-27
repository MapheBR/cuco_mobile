---
name: api-and-mock-server
description: Use esta skill para projetar contratos REST, implementar o MockServer local e garantir que ele funcione perfeitamente para a apresentação.
---

## Padrões de API e MockServer
1. **Versionamento:** O `mock_server/` deve ficar dentro do repositório e subir com um único comando documentado no `README.md`.
2. **Realismo:** Implemente respostas de sucesso (`200`, `201`), respostas de erro (`400`, `401`, `404`, `422`) para testar fluxos de exceção na UI e um pequeno delay simulado (ex: 300ms) para demonstrar estados de loading.
3. **Contrato Único:** Qualquer alteração de rota ou campo no MockServer exige atualização imediata em `docs/03-api-contracts.md` e nos Models Dart.
