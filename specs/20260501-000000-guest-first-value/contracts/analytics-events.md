# Contract: Analytics events

Objetivo: medir redução de fricção (primeiro valor), impacto de ads, eficácia de indicação e conversão para premium.

## User properties
- `user_type`: `anonymous|authenticated`
- `is_premium`: `true|false`
- `indication_code`: string (se houver)
- `install_age_days_bucket`: `0|1|2-3|4-6|7+` (proposto)

## Eventos novos (propostos)

### Boot / Auth
- `guest_auto_signin_started`
  - params: `timestamp`
- `guest_auto_signin_succeeded`
  - params: `timestamp`, `uid_present`, `installId_present`
- `guest_auto_signin_failed`
  - params: `timestamp`, `error_code`, `error_message`

### Installation
- `installation_created`
  - params: `timestamp`, `installId`, `platform`
- `installation_seen`
  - params: `timestamp`, `installId` (opcional reduzir volume)

### Referral / Indication
- `indication_captured`
  - params: `timestamp`, `code`, `source=branch`
- `indication_attributed`
  - params: `timestamp`, `code`, `installId`, `first_wins=true`
- `indication_attribution_skipped`
  - params: `timestamp`, `reason=already_attributed|disabled|no_installId`

### Usage limits
- `usage_limit_effective`
  - params: `timestamp`, `effective_limit`, `days_since_install`
- `usage_limit_reached`
  - params: `timestamp`, `effective_limit`, `usage_count`, `days_since_install`

### Watermark
- `watermark_applied`
  - params: `timestamp`, `quality=low|high`, `reason=free|low_quality`

### Ads (impact)
Reusar existentes (`ad_viewed`, `ad_event`) e adicionar:
- `interstitial_blocked_by_policy`
  - params: `timestamp`, `qtyUsed`, `minUsage`, `reason` (ex.: `too_early|premium|disabled`)

## Análise de Impacto de Ads — Métricas e Cohorts

### Objetivo
Balancear receita de ads vs retenção (D1/D7) para evitar que interstitials causem churn prematuro.

### Cohorts
| Dimensão | Valores |
|---|---|
| `user_type` | `anonymous` / `authenticated` |
| `install_age_days_bucket` | `0` / `1` / `2-3` / `4-6` / `7+` |
| `is_premium` | `true` / `false` |
| `indication_code` | presente / ausente |

### Métricas-chave

#### Retenção
- **D1 retention**: % usuários que abrem o app no dia seguinte à instalação
- **D7 retention**: % usuários que abrem o app 7 dias após instalação
- Segmentar por: `install_age_days_bucket`, `user_type`

#### Ads vs Retenção
- Taxa de `interstitial_blocked_by_policy` com `reason=below_min_usage` nos primeiros 2 dias
- Comparar D1 de cohorts com `interstitialMinUsageBeforeShowing = 0` vs `>= 3`
- Funil: `symmetry_analysis_started` → ad shown → `symmetry_analysis_completed` (taxa de abandono pós-ad)

#### Indicação / Referral
- Conversão por cohort `indication_code` presente vs ausente
- Tempo até conversão premium (`premium_upgrade`) para usuários com referral
- `indication_attributed` por código embaixadora (filtrar top 10)

#### Watermark
- Taxa de `watermark_applied` vs sessões free
- Correlação `watermark_applied` → `paywall_result=purchased` nos 7 dias seguintes

### Checklist de análise (pós-deploy)
- [ ] D+1: Confirmar que `guest_auto_signin_succeeded` representa > 95% dos boots
- [ ] D+1: Verificar `interstitial_blocked_by_policy` não > 30% dos starts (indicaria config agressiva)
- [ ] D+3: Comparar D1 retention do cohort pre vs pós guest-first
- [ ] D+7: Verificar se usuários com `indication_code` convertem >= 2× mais que sem código
- [ ] D+7: Avaliar se `watermark_applied` está correlacionado com paywall opens
- [ ] D+14: Decidir ajuste de `interstitialMinUsageBeforeShowing` baseado em retenção D7


- `symmetry_analysis_started`
- `symmetry_analysis_completed`
- `paywall_result`
- `premium_upgrade`
- `ad_viewed`
- `user_actions` (ex.: `symmetry_opened`, `limit_reached`, etc.)

