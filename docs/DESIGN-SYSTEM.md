# Design System — CUCO

Documentação de referência do pacote `cuco_design_system`. Esta é a **fonte da verdade** para tokens, tema, componentes e regras de marca usadas pelo app e pela galeria.

> ** pública:** `packages/design_system/` é um pacote Flutter local (`path: packages/design_system`), sem dependências externas além do próprio SDK. O app consome tudo pelo barrel `package:cuco_design_system/cuco_design_system.dart`.

---

## 1. Princípios

| Princípio | Como se aplica |
|---|---|
| **Semântica antes de decoração** | Cores de domínio passam por `context.semanticColors`; nunca por literais de cor. |
| **Dados formatados na borda** | O design system recebe `String` já formatada (data, hora, status). Ele não conhece domínio. |
| **Acessibilidade por padrão** | Contraste AA, alvos ≥ 44 dp, `Semantics` quando necessário e respeito a `MediaQuery.disableAnimationsOf`. |
| **Imutabilidade** | Widgets recebem dados e devolvem nova árvore; ViewModels usam `copyWith`. |
| **Arte única da marca** | Logo e wordmark vêm de PNGs oficiais. Não redesenhar com `CustomPainter` fora do legado. |

```mermaid
graph LR
  A[Tokens] --> B[ThemeData / AppSemanticColors]
  B --> C[Componentes base]
  A --> C
  C --> D[Componentes CUCO]
  D --> E[Scenes MVVM do app]
  E --> F[Galeria example/]
```

---

## 2. Identidade de marca

### 2.1 Arte oficial

Os assets ficam em `packages/design_system/assets/brand/` e são declarados no `pubspec.yaml` do pacote. Referência: `CucoBrandAssets`.

| Asset | Uso | Variantes |
|---|---|---|
| `cuco_logo_on_dark.png` | Lockup completo sobre navy | fundo escuro |
| `cuco_logo_on_light.png` | Lockup completo sobre superfícies claras | fundo claro |
| `cuco_wordmark_on_dark.png` / `cuco_wordmark_on_light.png` | Nome sozinho, espaços compactos | escuro / claro |
| `cuco_mark_on_dark.png` / `cuco_mark_on_light.png` | Pássaro sozinho, ícones | escuro / claro |

```dart
// Lockup completo (splash e entrada do app)
const CucoLogoImage(width: 260, onDark: true)

// Nome somente (telas internas)
const CucoWordmark(fontSize: 13, onDark: true)

// Pássaro somente
const CucoMarkImage(height: 40, onDark: true)
```

Regras de uso:

- Manter a proporção original (lockup `4,376:1`, wordmark `3,4826:1`, pássaro `1,5087:1`).
- Não repetir o nome CUCO em texto ao lado da logo.
- `CucoLogo` e `CucoFlyingBird` são **LEGADO v3**, mantidos apenas para os testes da aula e a galeria.

### 2.2 Paleta

| Token | Valor | Uso |
|---|---|---|
| `primary` | `#0B1B3D` | Logo, botões, texto principal |
| `accent` | `#FF7A00` | Formas e destaques (texto sempre navy sobre ele) |
| `warning` | `#8A4306` | Texto de atenção sobre branco |
| `confirmed` | `#1F7A52` | Status confirmada |
| `cancelled` | `#B42E2E` | Status cancelada |
| `muted` | `#5B6475` | Texto auxiliar |
| `background` | `#F4F6FA` | Fundo das telas |
| `surface` | branco | Cards, sheets, nav bar |
| `outline` / `outlineStrong` | `#DCE1E8` / `#B8C1CF` | Bordas |

Contraste verificado: principal ≈ 16:1, muted ≈ 6:1, confirmed ≈ 5,3:1, cancelled ≈ 6,2:1, navy sobre laranja ≈ 6,5:1 — todos acima de 4,5:1 (AA).

### 2.3 Tipografia

`AppTypography` define a escala sem fontes externas:

| Token | Tamanho / peso | Uso |
|---|---|---|
| `displayLarge` | 40 / 700 | Dia do próximo turno |
| `headlineMedium` | 26 / 700 | Título da tela / saudação |
| `titleLarge` | 22 / 600 | Título de card |
| `titleMedium` | 16 / 600 | Título de lista |
| `titleSmall` | 14 / 600 | Rótulo forte |
| `bodyLarge` / `bodyMedium` / `bodySmall` | 16 / 14 / 13, peso 400 | Corpo |
| `labelLarge` / `labelSmall` | 15 / 11, peso 600 | Ações e metadados |

`AppTypography.tabularFigures` deve ser usado em horas e valores monetários.

---

## 3. Tokens estruturais

| Classe | Valores |
|---|---|
| `AppSpacing` | `xxs 2`, `xs 4`, `sm 8`, `md 12`, `lg 16`, `xl 24`, `xxl 32`, `xxxl 48`, `screen 16` |
| `AppRadius` | `sm 6`, `md 10`, `lg 16`, `xl 28`, `pill 999` + `*All` prontos |
| `AppDurations` | `fast 120 ms`, `normal 220 ms`, `slow 400 ms` |
| `AppShadow` | `soft` — elevação única, discreta |

Regra visual: **uma** superfície elevada por tela. O hero da Home usa `AppShadow.soft`; listas usam divisórias, não cards idênticos empilhados.

---

## 4. Tema

`AppTheme.light()` e `AppTheme.dark()` constroem `ThemeData` completo: `ColorScheme`, `TextTheme`, botões, campos, cards, snackbars, navigation bar e a extensão `AppSemanticColors`.

```dart
MaterialApp(
  theme: AppTheme.light(),
  darkTheme: AppTheme.dark(),
  themeMode: ThemeMode.light, // identidade v4 é clara
  home: const MinhaTela(),
)
```

`context.semanticColors` expõe `confirmed`, `pending`, `cancelled`, `warning`, `muted`. Os aliases `income` / `expense` / `transfer` existem apenas para componentes legados.

> **Atenção:** telas que pintam fundo navy diretamente precisam de um `Material` ancestral. Sem ele, `Text` cai em `DefaultTextStyle.fallback()` e recebe sublinhado amarelo duplo. `CucoSplash` e `AuthBackdrop` já corrigem isso; existe teste de regressão em `test/components/cuco_navy_surface_test.dart`.

---

## 5. Catálogo de componentes

### 5.1 Base

| Componente | Props principais | Estados |
|---|---|---|
| `AppButton` | `label`, `onPressed`, `variant`, `isLoading`, `icon`, `expanded` | primary / secondary / text, loading, desabilitado |
| `AppTextField` | `label`, `controller`, `hint`, `errorText`, `prefixIcon`, `suffix` | normal, erro, desabilitado |
| `PasswordField` | `showStrength`, `errorText`, `onChanged` | mostrar/ocultar, força |
| `AppScaffold` | `body`, `title`, `actions`, `leading`, `bottom`, `padded`, `showAppBar` | com/sem app bar |
| `AppEntrance` | `child`, `index` | fade + 8 dp uma vez; desligado com reduce motion; nunca envolve a nav bar |
| `StateView` | `.loading()`, `.empty()`, `.error()` | carregando, vazio, erro com retry |
| `Gap` | `size` | `xxs`…`xxxl` |
| `SectionHeader` | `title`, `actionLabel`, `onAction` | com/sem ação |
| `AppAvatar` | `name`, `imageUrl`, `size` | imagem ou iniciais |

### 5.2 Marca

| Componente | Finalidade |
|---|---|
| `CucoLogoImage` | Lockup oficial (bird + wordmark) a partir do PNG |
| `CucoWordmark` | Nome oficial sozinho |
| `CucoMarkImage` | Pássaro oficial sozinho |
| `CucoLockup` | Compatibilidade: delega a `CucoLogoImage` |
| `CucoLockupFloat` | Mesmo lockup com flutuação; desliga com reduce motion |
| `CucoSplash` | Fundo navy, lockup, mensagem e barra de progresso |

### 5.3 Escalas e domínio

| Componente | Finalidade |
|---|---|
| `ShiftStatusChip` | Status com contraste AA; variante `onDark` para o hero navy |
| `ShiftViewData` | DTO de apresentação imutável (`copyWith`) |
| `ShiftFilterBar` | Filtros Todas / Confirmadas / Pendentes / Canceladas |
| `ShiftListCard` | Card de lista com status |
| `ShiftTimelineTile` | Timeline vertical com marcador por status |
| `ShiftSummaryCard`, `ShiftCard` | Legado da aula |
| `ShiftCalendar` | Calendário mensal com marcadores por dia |

### 5.4 Interação e feedback

| Componente | Finalidade |
|---|---|
| `NextShiftHero` | Destaque do próximo turno (superfície elevada única) |
| `QuickActions` | Atalhos Trocar / Calendário / Ponto |
| `StatStrip` | Três métricas em linha, sem card |
| `NotificationBell` | Sino com contador e `Semantics` |
| `SwapCard`, `SwapRequestSheet` | Troca e solicitação (bottom sheet com `showDragHandle: false`) |
| `AttendanceClock` | Relógio de ponto com rótulos de local/pausa |
| `ConfirmSheet` | Confirmação de ação destrutiva |
| `CucoToast` | Feedback temporário (4 s, não bloqueia) |
| `SkeletonView`, `StateView` | Carregamento e estados vazios/erro |

### 5.5 Legado (v3)

`CucoLogo` (pássaro com relógio), `CucoFlyingBird`, `MoneyText`, `CategoryBar`, `BalanceCard`, `TransactionTile` — mantidos para os testes da aula e a galeria. **Não usar em telas novas.**

---

## 6. Acessibilidade

- **Contraste:** todos os pares de texto ≥ 4,5:1; chips de status usam tokens próprios.
- **Alvos:** ações ≥ 44 dp; `SectionHeader` usa `TextButton` com `Semantics`.
- **Movimento:** `CucoLockupFloat` e a splash respeitam `MediaQuery.disableAnimationsOf`.
- **Leitores de tela:** ícones com tooltip/aria, imagens com `semanticLabel`, botões com `Semantics(button: true)`.
- **Foco:** não desativar o indicador de foco globalmente (o sublinhado corrigido não era foco).

---

## 7. Como usar

```dart
import 'package:cuco_design_system/cuco_design_system.dart';

class MinhaTela extends StatelessWidget {
  const MinhaTela({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Exemplo',
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.screen),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Título',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: context.semanticColors.muted,
                  ),
            ),
            const Gap.md(),
            AppButton(label: 'Confirmar', onPressed: () {}),
          ],
        ),
      ),
    );
  }
}
```

> `context.semanticColors` serve para **cores**, não para estilos de texto. Para texto use `Theme.of(context).textTheme`.

---

## 8. Galeria e testes

```sh
cd packages/design_system
flutter test          # 54 testes de widget/token/tema
cd example
flutter run -d chrome # galeria interativa
```

A galeria (`example/lib/pages/`) organiza: tokens, botões, campos, listas, estados, marca, escalas, reforma visual e padrões de movimento.

### Checklist para novo componente

1. Criar em `lib/src/components/<nome>.dart` com `const` constructor e `key`.
2. Exportar no barrel `cuco_design_system.dart`.
3. Usar apenas tokens (`AppColors`, `AppSpacing`, `AppRadius`, `AppDurations`).
4. Respeitar reduce motion e alvos de toque.
5. Escrever teste de widget em `test/components/<nome>_test.dart`.
6. Adicionar à galeria e a esta tabela.
