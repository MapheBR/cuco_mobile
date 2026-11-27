---
name: flutter-design-system
description: Use esta skill ao trabalhar no pacote packages/design_system para criar tokens, temas, componentes reutilizáveis e o Sample App.
---

## Padrões do Design System Flutter
1. **Organização:** Mantenha tokens (cores, tipografia, espaçamentos), `ThemeData`, componentes atômicos/compostos e o arquivo barrel de exportação pública bem estruturados dentro de `packages/design_system/`.
2. **Qualidade de Código:** Use construtores `const` sempre que possível, elimine valores mágicos (cores/tamanhos fixos) usando apenas tokens e adicione comentários DartDoc (`///`) em todas as classes e parâmetros públicos.
3. **Sample App:** Todo novo componente deve ser imediatamente adicionado ao Sample App do Design System com exemplos interativos de seus estados (normal, loading, erro, desabilitado).
