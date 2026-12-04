> **Documento histórico; não referência atual.** Ver `README`, `docs/DESIGN-SYSTEM.md`, `docs/02`, `docs/03`, `docs/04`, `docs/PADROES`, `mock_server/README`. `docs/05` legado. Confirmar no código/testes.

# Plano de Mudança — Identidade Minimalista v4

Base: `cuco-wireframes-v4-identidade-minimalista.html` ( fornecido ) + novo lockup CUCO (cuco branco minimalista com linhas laranja + wordmark).

## Diagnóstico do que muda

| Eixo | Antes (v3, atual no código) | Depois (v4) |
|---|---|---|
| Marca | Cuco com relógio em todas as telas; wordmark maiúsculo 40/700 | **Lockup completo só na splash**; demais telas = somente "CUCO" |
| Laranja | `#F58220` | **`#FF7A00`** (forma) + `#8A4306` (texto sobre branco) |
| Verde / vermelho | `#2E9E6B` / `#D64545` | **`#1F7A52`** / **`#B42E2E`** |
| Fundo /-muted | `#F5F7FA` / `#667085` | **`#F4F6FA`** / **`#5B6475`** |
| Splash | Cuco voando com asas batendo | Logo completa flutuando suavemente, ≥1,5s, reduced-motion estático |
| Login | Erro em banner | Erro junto ao campo + "Esqueci minha senha" |
| Home | 2 abas, resumo e timeline | 4 abas, sino com badge, atalhos (Trocar/Calendário/Ponto), estado "Em turno" |
| Telas | 4 | 14 (abertura, acesso, recuperação, início, calendário, escalas, notificações, detalhe×2, ponto, troca, trocas, perfil, sair) |
| Estados | loading/empty/error | skeleton, vazio com ação, erro humano, offline com cache, toast |

## Etapas (ordem obrigatória)

1. **Documentação:** substituir `docs/wireframes.html` pela v4 fornecida; refazer `docs/01-tema-e-prototipo.md` com o fluxo e as regras de marca da v4.
2. **Tokens:** atualizar `AppColors` com a nova paleta e `AppTypography` (26/700 títulos, 14/400 corpo).
3. **Design System:**
   - `CucoLockup` (logo completa minimalista via `CustomPainter`, só splash).
   - `CucoWordmark` ("CUCO" arredondado, peso forte, espaçamento discreto) para as demais telas.
   - `CucoSplash` usa o lockup com flutuação suave.
   - `AuthBackdrop` usa somente o wordmark.
   - Novos: atalhos, calendário, cards de lista, notificação, troca, configurações, skeleton, toast, sheets de confirmação/troca, relógio de ponto.
4. **Telas (MVVM preservado):** splash, login, home, detalhe, perfil + calendário, escalas, notificações, trocas, ponto e recuperação de senha.
5. **Validação:** `flutter analyze` 0 issues; `flutter test` 100%; testes de viewport pequeno.
6. **Entrega:** commit conventional + push.

## Restrições preservadas
- ViewModel = `ChangeNotifier`; View só renderiza; Factory + Coordinator; injeção via construtor.
- Componentes visuais novos entram em `packages/design_system/` e são exportados pelo barrel.
- Nenhuma dependência externa nova.
- A logo completa **nunca** aparece fora da splash.
