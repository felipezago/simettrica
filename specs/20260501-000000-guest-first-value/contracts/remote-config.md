# Contract: Remote Config keys

## Existing
- `maxUsageLimit` (int) — limite diário final (steady-state).
- `bannerEnabled` (bool)
- `interstitialEnabled` (bool)
- `rewardedEnabled` (bool)
- `interstitialMinUsageBeforeShowing` (int) — mínimo de usos antes de interstitial.

## New (proposed)

### Auth / Guest gating
- `guestAuthEnabled` (bool, default: true)
  - Quando `true`, app tenta `signInAnonymously()` se não houver sessão.

### Usage ramp
- `usageRampEnabled` (bool, default: true)
- `usageRampScheduleJson` (string, default exemplo):
  - `{"0":10,"1":9,"2":8,"3":7,"4":6,"5":5}`
  - Chaves são dias desde instalação (int como string).
  - Valor é limite diário efetivo.
- `usageRampDefaultLimit` (int, default: 5)
  - Usado quando não existir chave para o dia.

### Watermark
- `watermarkEnabled` (bool, default: true)
- `watermarkFreeOnly` (bool, default: true)
- `watermarkText` (string, default: "Simettrica")
- `watermarkOpacity` (double/num, default: 0.18)

### Referral / Indication
- `referralsEnabled` (bool, default: true)

## Notes
- Defaults devem existir no app para todos os novos parâmetros.
- Keys novas devem ser lançadas com rollout gradual (ex.: `guestAuthEnabled` inicialmente 0% se necessário).
