# Implementation Plan: Guest-first + Indicação + Anti-abuso por instalação (Simettrica)

**Branch**: `20260501-000000-guest-first-value` | **Date**: 2026-05-01 | **Spec**: `specs/20260501-000000-guest-first-value/spec.md`
**Input**: Feature specification from `specs/20260501-000000-guest-first-value/spec.md`

**Note**: This template is filled in by the `/speckit.plan` command. See `.specify/templates/plan-template.md` for the execution workflow.

## Summary

Permitir que o usuário chegue ao “primeiro valor” (primeira análise de simetria) sem cadastro, via login automático com Firebase Anonymous Auth.

Mudanças principais (sem criar novas telas complexas):
- Auth: auto-login anônimo no boot; anônimo não passa por verificação de e-mail.
- Indicação (Branch): captura no boot, persistência local e atribuição ao backend para guest e logado.
- referredUsers: trocar de “contas criadas” para “instalações atribuídas”, com deduplicação.
- Limites: controle diário por instalação (installId/deviceId) + rampa por dias desde instalação via Remote Config.
- Screenshot: remover bloqueio e aplicar watermark no resultado exportado/salvo para free/baixa qualidade.
- Ads: manter política de interstitial (mínimo 3 usos) e medir impacto.

## Technical Context

<!--
  ACTION REQUIRED: Replace the content in this section with the technical details
  for the project. The structure here is presented in advisory capacity to guide
  the iteration process.
-->

**Language/Version**: Dart 3.x (Flutter; ver `pubspec.yaml`)  
**Primary Dependencies**: Flutter + Provider; Firebase (Auth/Firestore/Remote Config/Analytics); Branch SDK; RevenueCat (`purchases_flutter`/`purchases_ui_flutter`); Google Mobile Ads  
**Storage**: Firestore + SharedPreferences (estado local de tutorial/indicação/instalação)  
**Testing**: `flutter test` (já existe pasta `test/`) + qualidade via `flutter analyze` e `dart format`  
**Target Platform**: iOS + Android
**Project Type**: mobile-app (Flutter)  
**Performance Goals**: 60 fps no fluxo de medição (zoom/pan/overlays); export/geração de imagem sem travar UI  
**Constraints**: integrações (Auth/Remote Config/Branch/Purchases/Ads) com fallback e sem crash; evitar trabalho pesado no thread de UI  
**Scale/Scope**: base existente (500+ usuários); mudanças devem ser compatíveis e com rollout gradual

<!--
Repo default (Simettrica) suggested fill:

**Language/Version**: Dart 3.x (Flutter; see pubspec.yaml SDK constraint)
**Primary Dependencies**: Flutter, Provider, Firebase (Auth/Firestore/Remote Config/Analytics), Purchases, Google Mobile Ads
**Storage**: Firestore + local preferences (shared_preferences)
**Testing**: flutter_test (+ flutter analyze / dart format as quality gates)
**Target Platform**: iOS + Android
**Project Type**: mobile-app (Flutter)
**Performance Goals**: 60 fps em interações (medição/zoom/pan/overlays)
**Constraints**: evitar trabalho pesado no thread de UI; cuidado com memória em processamento de imagens
-->

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

Derivado de `.specify/memory/constitution.md`:
- Qualidade: manter `flutter analyze` limpo, `dart format` aplicado, e `flutter test` cobrindo a lógica crítica alterada (auth/limite/referral).
- UX: não introduzir estilos fora do tema; estados de loading/erro consistentes; textos via `l10n` quando houver mudanças.
- Performance: não bloquear UI em inicialização; processamento de watermark/compressão fora do caminho crítico da UI.
- Confiabilidade do fluxo de medição: não alterar lógica de medição/coords; watermark deve ocorrer apenas no export/salvar.
- Telemetria: instrumentação leve, sem dados sensíveis; falha segura.

GATE status: **PASS (planejado)** — o design proposto mantém o fluxo de medição e adiciona apenas camadas de boot/services e persistência.

## Project Structure

### Documentation (this feature)

```text
specs/[###-feature]/
├── plan.md              # This file (/speckit.plan command output)
├── research.md          # Phase 0 output (/speckit.plan command)
├── data-model.md        # Phase 1 output (/speckit.plan command)
├── quickstart.md        # Phase 1 output (/speckit.plan command)
├── contracts/           # Phase 1 output (/speckit.plan command)
└── tasks.md             # Phase 2 output (/speckit.tasks command - NOT created by /speckit.plan)
```

### Source Code (repository root)
```text
lib/
├── main.dart
├── core/
│   ├── pages/            # ex.: Root, Home
│   ├── tools/            # misc (deviceId), image utils (compress/screenshot)
│   ├── theme/
│   └── components/
├── data/
│   ├── model/
│   └── services/         # RemoteConfig, Analytics, UserService, DailyUsage...
├── features/
│   ├── user/             # login/signup/email verification/providers
│   ├── symmetry/          # analyzer + UI + save preview
│   ├── tutorial/
│   └── ambassador/
└── l10n/

test/
├── tutorial_service_test.dart
└── image_quality_test.dart

android/ ios/             # plataformas
```

**Structure Decision**: Manter a estrutura atual por camadas (`core/`, `data/`, `features/`) e introduzir serviços focados (ex.: `InstallationService`, `ReferralAttributionService`, `UsageLimitByInstallService`) dentro de `lib/data/services/`.

## Complexity Tracking

> **Fill ONLY if Constitution Check has violations that must be justified**

| Violation | Why Needed | Simpler Alternative Rejected Because |
|-----------|------------|-------------------------------------|
| N/A | N/A | N/A |

## Detailed Plan (no code)

### Phase A — Boot + Guest Auth (first value)
**Goal**: abrir o app e cair no Root automaticamente via anonymous auth.

Steps:
1. Introduzir um “boot/auth gate” (no `main.dart`/app start) que:
  - Se não existir usuário, chama `signInAnonymously()`.
  - Se existir usuário anônimo, não exige `emailVerified`.
  - Se existir usuário não-anônimo e não verificado, mantém o fluxo atual de EmailVerification.
2. Ajustar `UserProvider.refreshUser()`/`UserService.getUserDetails()` para não quebrar para guest:
  - garantir doc mínimo em `users/{uid}` quando necessário, ou tratar ausência de doc de forma “safe”.
3. Setar Analytics user properties:
  - `user_type=anonymous|authenticated`.

Acceptance criteria:
- Usuário sem sessão abre o app e chega ao Root sem passar por Login.
- Usuário anônimo nunca vê EmailVerification.
- Usuários existentes continuam com o fluxo atual.

### Phase B — Installation identity (installId + installDate)
**Goal**: ter identidade por instalação para anti-abuso e referral.

Steps:
1. Criar `InstallationService`:
  - obter/gerar `installId` (preferencial: Firebase App Installations ID), cache em SharedPreferences.
  - persistir `installDate` na primeira execução.
2. Criar/atualizar `installations/{installId}` no Firestore:
  - `installDate`, `platform`, `uid` atual, e timestamps.

Acceptance criteria:
- `installId` é estável enquanto a instalação existir.
- `installDate` é persistida e usada para cálculo de rampa.

### Phase C — Referral capture no boot + atribuição
**Goal**: indicação funciona sem signup/login.

Steps:
1. Mover o listener do Branch (atualmente no Login) para um local global (boot/app init).
2. Persistir `pendingIndicationCode` localmente quando capturado.
3. Após `installId` e auth estarem prontos, atribuir `pendingIndicationCode`:
  - atualizar `installations/{installId}` com `indicationCode` (first-wins) e `attributedAt`.
  - opcionalmente refletir em `users/{uid}.indicationCode` para compatibilidade e paywall.
4. Garantir que `getOffering(...)` receba `indicationCode` para guest:
  - origem do code: preferir `users/{uid}.indicationCode`; fallback para estado local.

Acceptance criteria:
- Abrir Branch link com `indication_code` antes de qualquer cadastro → paywall usa offering com desconto.
- `pendingIndicationCode` não é apagado antes da atribuição confirmada.

### Phase D — referredUsers = instalações atribuídas (>=50)
**Goal**: discount tier baseado em instalações, com deduplicação.

Steps:
1. Introduzir `referral_stats/{indicationCode}.installCount` (fonte para paywall).
2. Implementar atualização server-side (Cloud Function) que:
  - incrementa `installCount` ao criar uma instalação com `indicationCode`.
  - é idempotente por `installId` (não contar duas vezes).
3. Atualizar `AmbassadorProvider/Service` para ler `installCount` (stats) em vez de contar `users`.

Acceptance criteria:
- Contagem não duplica a mesma instalação.
- `>=50` resulta em `20_off`, senão `10_off`.

### Phase E — Limite diário por instalação + rampa por dias
**Goal**: reduzir abuso e aumentar “first-week” engagement.

Steps:
1. Novo serviço de uso baseado em `installId` (`UsageLimitByInstallService`):
  - persistência em `usageLimitsByInstall/{installId}`.
  - mantém semântica atual: reset diário, `rewarded` por dia.
2. Calcular `effectiveMaxUsageLimit`:
  - `daysSinceInstall` com base em `installDate`.
  - rampa configurável via Remote Config (ex.: `usageRampScheduleJson`).
3. Migração compatível:
  - para usuários existentes, ao primeiro uso com installId, opcionalmente copiar estado de `usageLimits/{uid}` para `usageLimitsByInstall/{installId}` (uma vez).

Acceptance criteria:
- Guest e logado compartilham o mesmo limite por instalação.
- Dia 0 tem limite maior e converge para `maxUsageLimit`.
- Usuários existentes não perdem o tracking de uso no dia (migração suave).

### Phase F — Watermark no export (remover bloqueio de screenshot)
**Goal**: permitir screenshot e proteger valor do premium.

Steps:
1. Remover dependência do bloqueio (`no_screenshot`) como estratégia para free.
2. No fluxo atual de salvar/exportar (onde já existe compressão/qualidade):
  - para free/low-quality, aplicar watermark nos bytes finais antes de salvar.
  - para premium/high-quality, não aplicar.
3. Validar performance: watermark deve ser aplicada fora do caminho de UI (mostrar loader já existente).

Acceptance criteria:
- Usuário free consegue tirar screenshot do sistema.
- Imagem salva/exportada em free contém watermark.
- Premium remove watermark e mantém alta qualidade.

### Phase G — Ads policy + validação de impacto
**Goal**: garantir interstitial não aparece cedo e medir impacto.

Steps:
1. Reafirmar `interstitialMinUsageBeforeShowing` (default 3 já existe).
2. Instrumentar eventos para entender bloqueios por policy (quando não mostrar).
3. Definir métrica de retenção vs receita: comparar cohorts com/sem interstitial precoce.

Acceptance criteria:
- Interstitial nunca aparece antes de `minUsage`.
- Eventos permitem medir efeito em retenção/conversão.

## Analytics & Experimentation
- Implementar eventos e propriedades do contrato em `contracts/analytics-events.md`.
- Dashboards sugeridos:
  - Tempo até `symmetry_analysis_started` (primeiro valor).
  - Taxa de `symmetry_analysis_completed` no dia 0.
  - Conversão para premium (paywall → purchased/restored) segmentado por `user_type` e `install_age_days_bucket`.
  - Receita ads vs retenção D1/D7 (cohorts).

## Rollout strategy
- Usar Remote Config como “feature flags”:
  - `guestAuthEnabled`, `referralsEnabled`, `usageRampEnabled`, `watermarkEnabled`.
- Rollout recomendado:
  1) 5%: guest auth + instalação + logs (sem mudar limites)
  2) 25%: habilitar limite por instalação + rampa
  3) 50%: habilitar referrals por instalação + stats
  4) 100%: habilitar watermark e remover screenshot-block
- Monitorar crashes, tempo de boot, queda em `symmetry_analysis_started`, e alterações de receita.

## Migration / Compatibility notes
- `users/{uid}` existente permanece; apenas adicionar doc mínimo para guest quando necessário.
- `usageLimits/{uid}` permanece por um período; migração para `usageLimitsByInstall/{installId}` ocorre sob flag.
- referredUsers muda de fonte; manter fallback temporário (read-only) até stats estabilizar.

## Open Questions (to confirm before implementation)
- Qual pacote/SDK será usado para obter Firebase Installations ID (preferido) e como lidar com ausência/erro (fallback).
- Precisamos de Cloud Functions no projeto (recomendado) ou aceitaremos `count()` no client inicialmente?
- Regra de atribuição (first-wins) está aprovada como política de produto?
