<!--
Sync Impact Report

- Version change: template placeholders -> 1.0.0
- Modified principles:
  - PRINCIPLE_1_NAME (placeholder) -> I. Qualidade de Código (NÃO NEGOCIÁVEL)
  - PRINCIPLE_2_NAME (placeholder) -> II. Consistência de UX e Design System
  - PRINCIPLE_3_NAME (placeholder) -> III. Performance por Padrão (Sem Jank)
  - PRINCIPLE_4_NAME (placeholder) -> IV. Confiabilidade do Fluxo de Medição
  - PRINCIPLE_5_NAME (placeholder) -> V. Telemetria e Experimentação sem Quebrar Experiência
- Added sections:
  - Requisitos Não-Funcionais (UX e Performance)
  - Fluxo de Desenvolvimento e Qualidade
- Removed sections: none
- Templates requiring updates:
  - ✅ .specify/templates/plan-template.md (updated)
  - ✅ .specify/templates/spec-template.md (updated)
  - ✅ .specify/templates/tasks-template.md (updated)
- Follow-up TODOs: nenhum
-->

# Simettrica Constitution

## Core Principles

### I. Qualidade de Código (NÃO NEGOCIÁVEL)
Todo PR MUST manter o projeto estável e com qualidade mínima verificável:

- `flutter analyze` sem erros/warnings relevantes
- `dart format` aplicado (sem diffs de formatação)
- `flutter test` para lógica crítica ou código com testes existentes

O código MUST continuar legível e com responsabilidades claras por camada (`core/`, `data/`, `features/`).

### II. Consistência de UX e Design System
A experiência do usuário MUST ser consistente entre telas e estados.

- NÃO introduzir estilos fora do tema existente (evitar cores hardcoded e tipografia fora de `core/theme/`).
- Toda tela MUST tratar estados de carregamento, vazio e erro de forma clara.
- Todo texto ao usuário MUST ser localizável via `l10n`.

### III. Performance por Padrão (Sem Jank)
O app MUST permanecer responsivo, especialmente no fluxo de medição (zoom/pan/overlays).

- NÃO executar trabalho pesado no thread de UI (ex.: compressão/processamento de imagem).
- Fornecer feedback visual para operações com custo percebível (ex.: overlay de loading).
- Minimizar rebuilds: usar `const`, escopar watchers de estado e reduzir trabalho em `build()`.

### IV. Confiabilidade do Fluxo de Medição
O produto mede simetria facial com linhas guias; mudanças nesse fluxo MUST preservar:

- Precisão visual (alinhamento correto com zoom/pan)
- Consistência entre iOS/Android
- Robustez para imagens grandes, orientação/rotação e casos limite

Sempre que existir lógica de cálculo/transformação de coordenadas, ela MUST ser extraída para código testável fora da UI.

### V. Telemetria e Experimentação sem Quebrar Experiência
Integrações e experimentação (Firebase Analytics/Remote Config, Ads, Purchases, Branch) MUST ser:

- Leves (não bloquear UI nem degradar performance)
- Seguras (fallbacks claros; falha sem crash)
- Conformes (respeitar permissões de tracking/privacidade; não logar dados sensíveis)

## Requisitos Não-Funcionais (UX e Performance)

- Fluxos principais MUST ter navegação previsível (ex.: login -> verificação de e-mail -> app).
- Modos claro/escuro MUST manter legibilidade e contraste adequados.
- Operações de imagem MUST evitar risco de OOM (ex.: limitar resolução, compressão quando aplicável).
- Dependências e integrações MUST ter estratégia de falha segura e UX coerente.

## Fluxo de Desenvolvimento e Qualidade

- Toda mudança MUST ser feita via PR com descrição de motivação, abordagem e riscos.
- PRs que impactam UI MUST incluir evidência (screenshot ou vídeo curto) quando aplicável.
- Mudanças com potencial impacto de performance MUST incluir checagem objetiva (DevTools/profile) ou justificativa.
- Mudanças em integrações (Auth/Remote Config/Purchases/Ads) MUST incluir tratamento de erro e fallback.

## Governance

- Esta constituição define regras não-negociáveis para evoluir o Simettrica.
- Mudanças na constituição MUST ser feitas via PR e revisadas por pelo menos 1 mantenedor.
- Versionamento segue SemVer:
  - MAJOR: alteração incompatível de princípio/governança
  - MINOR: adição de princípio/expansão material de regras
  - PATCH: clarificações e ajustes editoriais
- A revisão de PR MUST checar aderência aos princípios (qualidade, UX, performance) antes de aprovar.

**Version**: 1.0.0 | **Ratified**: 2026-05-01 | **Last Amended**: 2026-05-01
