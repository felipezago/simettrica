# Tasks: Guest-first + Indicação + Anti-abuso por instalação (Simettrica)

**Input**: Design documents in `specs/20260501-000000-guest-first-value/`

- plan.md (required): `specs/20260501-000000-guest-first-value/plan.md`
- spec.md (required): `specs/20260501-000000-guest-first-value/spec.md`
- research.md: `specs/20260501-000000-guest-first-value/research.md`
- data-model.md: `specs/20260501-000000-guest-first-value/data-model.md`
- contracts/: `specs/20260501-000000-guest-first-value/contracts/`

**Tests**: Não incluídos como tasks (não solicitados no spec). Qualidade será garantida por `flutter analyze` + `dart format` + `flutter test` (existing) como gates.

## Phase 1: Setup (Shared Infrastructure)

- [X] T001 Atualizar/confirmar contratos do feature em specs/20260501-000000-guest-first-value/contracts/ (remote-config.md, firestore-schema.md, analytics-events.md)
- [X] T002 Definir flags de rollout e defaults no Remote Config em lib/data/services/remote_config_service.dart
- [X] T003 [P] Adicionar eventos/propriedades novas de analytics em lib/data/services/analytics_service.dart
- [X] T004 [P] Garantir que o boot inicializa serviços sem bloquear UI em lib/main.dart (ordem: Firebase init, RemoteConfig init, Branch init, Purchases init)
- [X] T005 Rodar gates de qualidade e ajustar o necessário: `dart format` e `flutter analyze` (analysis_options.yaml)

---

## Phase 2: Foundational (Blocking Prerequisites)

- [X] T006 Implementar `installId` + `installDate` locais (SharedPreferences) em lib/data/services/installation_service.dart
- [X] T007 [P] Adicionar dependência para Firebase Installations ID (ou alternativa aprovada) e documentar decisão em specs/20260501-000000-guest-first-value/research.md
- [X] T008 Persistir/atualizar documento `installations/{installId}` no Firestore em lib/data/services/installation_service.dart
- [X] T009 [P] Criar helpers para `daysSinceInstall` e `effectiveMaxUsageLimit` (rampa via Remote Config) em lib/data/services/usage_ramp_service.dart
- [X] T010 [P] Centralizar leitura de `indicationCode` (pending/attributed) em lib/data/services/indication_code_store.dart

**Checkpoint**: Foundation ready (installId + installDate + helpers + storage local) — user stories podem começar.

---

## Phase 3: User Story 1 — Guest-first “primeiro valor” com limite por instalação (Priority: P1) 🎯 MVP

**Goal**: Usuário abre o app e inicia análise de simetria sem cadastro, com controle anti-abuso por instalação e rampa por dias.

**Independent Test**:
- Reinstalar app → abrir → entrar no Root sem Login/EmailVerification.
- Iniciar simetria → tutorial permanece como hoje (quando aplicável).
- Limite diário funciona para guest e logado, baseado em instalação, com rampa (ver `usage_limit_effective` / `usage_limit_reached`).

### Implementation

- [X] T011 [US1] Implementar auto-login anônimo quando não houver sessão em lib/main.dart
- [X] T012 [US1] Ajustar gating de EmailVerification para pular quando `user.isAnonymous == true` em lib/main.dart
- [X] T013 [US1] Garantir que guest não quebra `refreshUser()`/leitura do Firestore (doc mínimo ou fallback) em lib/data/services/user_service.dart
- [X] T014 [US1] Propagar `user_type=anonymous|authenticated` e propriedades relacionadas (ex.: install age bucket) em lib/data/services/analytics_service.dart
- [X] T015 [US1] Criar novo serviço de limite por instalação em lib/data/services/usage_limit_by_install_service.dart (Firestore: `usageLimitsByInstall/{installId}`)
- [X] T016 [US1] Atualizar provider para usar o novo serviço de limite (e manter compatibilidade de permissão) em lib/features/user/providers/user.provider.dart
- [X] T017 [US1] Implementar migração suave de uso: ler `usageLimits/{uid}` (se existir) e copiar para `usageLimitsByInstall/{installId}` uma única vez (sob flag) em lib/data/services/usage_limit_by_install_service.dart
- [X] T018 [US1] Atualizar fluxo de “limit reached” para continuar funcionando com guest em lib/core/pages/home.page.dart
- [X] T019 [US1] Atualizar validações manuais do MVP em specs/20260501-000000-guest-first-value/quickstart.md

---

## Phase 4: User Story 2 — Indicação no boot + referredUsers por instalações (Priority: P2)

**Goal**: Deep link do Branch aplica desconto no paywall mesmo para guest; referredUsers passa a contar instalações deduplicadas.

**Independent Test**:
- Abrir link Branch com `indication_code=XXXXXX` antes de qualquer signup.
- Abrir paywall → offering muda (10_off/20_off) conforme contador de instalações.
- Reinstalar na mesma instalação não incrementa contador; nova instalação incrementa.

### Implementation

- [X] T020 [US2] Mover listener do Branch para o boot (fora do Login) em lib/main.dart
- [X] T021 [US2] Persistir `pendingIndicationCode` ao capturar deep link em lib/data/services/indication_code_store.dart
- [X] T022 [US2] Implementar atribuição “first-wins” ao backend (installations/{installId}.indicationCode) em lib/data/services/referral_attribution_service.dart
- [X] T023 [US2] Garantir que `indicationCode` fica acessível para paywall em guest (preferir users/{uid}.indicationCode com fallback local) em lib/core/tools/payment.dart
- [X] T024 [US2] Atualizar contagem de referrals para usar `referral_stats/{code}.installCount` em lib/data/services/ambassador_service.dart
- [X] T025 [US2] Ajustar provider para usar novo método de contagem (sem varrer `users`) em lib/features/ambassador/providers/ambassador.provider.dart
- [X] T026 [US2] Definir estratégia de server-side aggregation (Cloud Function) e registrar no contrato em specs/20260501-000000-guest-first-value/contracts/firestore-schema.md
- [~] T027 [US2] Criar bootstrap de Cloud Function (TypeScript) para manter `referral_stats` idempotente por `installId` em firebase/functions/src/index.ts
- [X] T028 [US2] Documentar comandos de deploy/teste do backend em specs/20260501-000000-guest-first-value/quickstart.md

---

## Phase 5: User Story 3 — Watermark no export (remover bloqueio de screenshot) (Priority: P3)

**Goal**: Free pode fazer screenshot, mas export/salvar de resultado recebe watermark; premium remove watermark e mantém alta qualidade.

**Independent Test**:
- Usuário free: screenshot do sistema funciona; imagem salva contém watermark.
- Usuário premium: imagem salva sem watermark.

### Implementation

- [X] T029 [US3] Remover chamadas de bloqueio de screenshot do fluxo do analyzer em lib/features/symmetry/pages/symmetry_analyzer_utils.dart
- [X] T030 [US3] Remover/encapsular `no_screenshot` para não ser usado como proteção (manter somente se houver outra utilidade) em lib/core/tools/image.dart
- [X] T031 [US3] Implementar aplicação de watermark nos bytes finais exportados quando free/low-quality em lib/core/tools/image.dart
- [X] T032 [US3] Integrar watermark ao fluxo atual de salvar (preview → processImageForSaving → save) em lib/features/symmetry/pages/symmetry_analyzer_utils.dart
- [X] T033 [US3] Adicionar evento `watermark_applied` e parâmetros mínimos em lib/data/services/analytics_service.dart
- [X] T034 [US3] Controlar watermark via Remote Config (keys) em lib/data/services/remote_config_service.dart

---

## Phase 6: User Story 4 — Ads: policy + validação de impacto (Priority: P3)

**Goal**: Interstitial respeita mínimo de uso e temos telemetria para balancear ads vs retenção.

**Independent Test**:
- Antes de `minUsage`, interstitial nunca aparece e loga “blocked by policy”.
- A partir de `minUsage`, comportamento permanece como hoje.

### Implementation

- [X] T035 [US4] Garantir que `interstitialMinUsageBeforeShowing` é aplicado consistentemente e logar “blocked by policy” quando não mostrar em lib/core/pages/home.page.dart
- [X] T036 [US4] Adicionar evento `interstitial_blocked_by_policy` no analytics em lib/data/services/analytics_service.dart
- [X] T037 [US4] Definir métricas/cohorts e checklist de análise (retenção D1/D7 vs ads) em specs/20260501-000000-guest-first-value/contracts/analytics-events.md

---

## Phase 7: Polish & Cross-Cutting Concerns

- [X] T038 [P] Ajustar user properties para segmentação (indication_code, install_age_days_bucket) em lib/data/services/analytics_service.dart
- [X] T039 Revisar migração/compatibilidade para usuários existentes e documentar fallback em specs/20260501-000000-guest-first-value/research.md
- [X] T040 Rodar o roteiro completo de validação manual e atualizar evidências em specs/20260501-000000-guest-first-value/quickstart.md
- [X] T041 Rodar `flutter test` (existing) e corrigir regressões relacionadas (test/)

---

## Dependencies & Execution Order

### Phase Dependencies
- Phase 1 (Setup) → Phase 2 (Foundational) → US1 (MVP)
- US2 depende de US1/Foundation (precisa de installId + auth boot).
- US3 pode ser implementada após US1 (não depende de referrals).
- US4 pode ser implementada após US1 (usa qtyUsed/minUsage).

### User Story Completion Order (dependency graph)
- P1: **US1** (guest-first + install identity + usage by install + ramp)
- P2: **US2** (indicação + stats)
- P3: **US3** (watermark)
- P3: **US4** (ads telemetry/policy validation)

## Parallel Opportunities

- Dentro da Foundation:
  - T007 e T009 e T010 podem rodar em paralelo.
- Após US1 (MVP):
  - US3 e US4 podem rodar em paralelo (arquivos diferentes).

## Parallel Example: US1

- T015 Criar serviço de limite por instalação em lib/data/services/usage_limit_by_install_service.dart
- T012 Ajustar gating de EmailVerification em lib/main.dart
- T014 Propriedades de analytics em lib/data/services/analytics_service.dart

## Parallel Example: US2

- T024 Atualizar contagem em lib/data/services/ambassador_service.dart
- T023 Ajustar paywall selection em lib/core/tools/payment.dart
- T022 Atribuição em lib/data/services/referral_attribution_service.dart

## Implementation Strategy

### MVP First (US1 only)
1) Executar Phase 1 e Phase 2
2) Entregar US1 (T011–T019)
3) Validar com `specs/20260501-000000-guest-first-value/quickstart.md`

### Incremental Delivery
- Adicionar US2 (indicação + stats)
- Adicionar US3 (watermark)
- Adicionar US4 (ads telemetry)

### Rollout
- Tratar `guestAuthEnabled`, `usageRampEnabled`, `referralsEnabled`, `watermarkEnabled` como flags em `lib/data/services/remote_config_service.dart`
- Ativar em porcentagens e monitorar os eventos definidos em `specs/20260501-000000-guest-first-value/contracts/analytics-events.md`
