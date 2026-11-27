# cuco_design_system

Tokens, tema e componentes visuais do app **CUCO**. Puro Flutter, sem dependência do domínio: datas, horas e status chegam já formatados como `String`.

```sh
flutter test                 # testes de widget
cd example && flutter run    # galeria de componentes (Sample App)
```

## Estrutura

- `lib/src/tokens/` — `AppColors`, `AppSpacing`, `AppRadius`, `AppTypography`, `AppDurations`
- `lib/src/theme/` — `AppTheme.light()`, `AppTheme.dark()`, `AppSemanticColors`
- `lib/src/components/` — átomos, moléculas e componentes CUCO
- `lib/cuco_design_system.dart` — barrel público (o arquivo antigo `carteira_design_system.dart` reexporta por compatibilidade)

## Componentes CUCO

| Componente | Uso |
|---|---|
| `CucoLogo` | Logo vetorial da marca, com ou sem wordmark |
| `CucoFlyingBird` | Cuco animado da tela de login (flutuação, asas e linhas de velocidade) |
| `ShiftStatusChip` | Chip de status: confirmada / pendente / cancelada |
| `ShiftCard` | Card de escala na lista |
| `ShiftSummaryCard` | Resumo do dashboard (total, confirmadas, horas) |
| `ShiftFilterBar` | Filtros da lista de escalas |
| `ShiftViewData` | DTO de apresentação imutável com `copyWith` |

## Paleta

Azul-marinho `#0B1B3D` (primária) e laranja `#F58220` (acento), extraídos da logo. As paletas clara e escura usam os mesmos nomes de campos.
