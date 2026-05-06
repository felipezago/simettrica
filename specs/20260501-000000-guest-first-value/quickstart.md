# Quickstart (dev): Guest-first + Indicação + Anti-abuso por instalação

## Objetivo
Rodar e validar localmente os fluxos críticos sem criar novas telas:
1) app abre → auto-login anônimo → Root
2) tutorial continua igual
3) limite diário por instalação com rampa
4) Branch captura indicationCode no boot e paywall aplica offering com desconto
5) export/salvar imagem free aplica watermark (sem bloquear screenshot)

## Pré-requisitos
- Firebase configurado (Auth, Firestore, Remote Config, Analytics)
- Branch configurado e deep links funcionando
- RevenueCat configurado com offerings `10_off` e `20_off`

## Passos de validação (manual)

### A) Guest auto-login
1. Desinstale e reinstale o app.
2. Abra o app.
3. Esperado: entra no app (Root) sem passar por Login/EmailVerification.
4. Esperado: user properties em analytics com `user_type=anonymous`.
5. Esperado: Firestore cria/atualiza `installations/{installId}` (best-effort; pode falhar offline sem quebrar o app).

### A2) Email verification (compatibilidade)
1. Faça login com uma conta existente com e-mail **não verificado**.
2. Esperado: continua abrindo `EmailVerificationPage` (apenas anônimo faz bypass).

### B) Tutorial (inalterado)
1. Primeira navegação para Simetria deve manter o fluxo existente.
2. Esperado: se tutorial não visto, abre `TutorialWelcomeScreen` e depois a análise.

### C) Indicação via Branch no boot (US2)
1. Abra um Branch link contendo `indication_code=XXXXXX` **antes** de abrir o app.
2. Abra o app.
3. Esperado: listener no boot (`main.dart`) captura o link e persiste `pendingIndicationCode` localmente.
4. Esperado: `indication_captured` é logado em Analytics.
5. Esperado: `ReferralAttributionService.attributeIndicationCode` grava `installations/{installId}.indicationCode = XXXXXX` (first-wins).
6. Clique no paywall (ex.: por limite de uso atingido).
7. Esperado: offering é selecionado usando o `indicationCode` mesmo para usuários guest (fallback para `attributedIndicationCode` ou `pendingIndicationCode` local).

> **Nota (Cloud Functions):** `referral_stats` não é mantido por Cloud Functions nesta versão.
> A contagem de referrals é calculada em tempo real via Firestore aggregation:
> `installations.where('indicationCode', == , code).count()`

### D) referredUsers por instalações
1. Com uma conta de embaixadora, gere links para o mesmo `indicationCode`.
2. Instale o app em dispositivos/instalações diferentes (cada um com installId único).
3. Abra cada instalação com o Branch link.
4. No painel do embaixador, verifique o contador de referrals.
5. Esperado: a contagem reflite o número de `installations/{installId}` onde `indicationCode == code` (sem duplicar a mesma instalação).

### E) Limite por instalação + rampa
1. Ajuste Remote Config `usageRampScheduleJson` (ex.: day0=15 ... day5=5).
2. No dia 0, execute múltiplas análises.
3. Esperado: limite efetivo maior que `maxUsageLimit`.
4. Após X dias (simular mudando `installDate` local em debug), limite converge para `maxUsageLimit`.
5. Esperado: Firestore usa `usageLimitsByInstall/{installId}` (não mais apenas `usageLimits/{uid}`).

### F) Watermark (sem bloquear screenshots) (US3)
1. Usuário free: gerar resultado e salvar/exportar.
2. Esperado: imagem salva contém o logo Simettrica (`dark_transparent.png`) no canto inferior direito.
3. Esperado: na tela de confirmação (Save Preview), o card de watermark exibe miniatura do logo e CTA "Saiba mais".
4. Usuário premium: imagem salva sem watermark.
5. Esperado: screenshots do sistema funcionam sempre (sem bloqueio).
6. Validar com `watermarkEnabled=false` no Remote Config: nenhuma watermark deve ser aplicada.

### G) Interstitial policy + telemetria (US4)
1. Configure `interstitialMinUsageBeforeShowing=5` no Remote Config.
2. Com 0–4 usos, inicie uma análise.
3. Esperado: interstitial **não** aparece; evento `interstitial_blocked_by_policy` é logado com `reason=below_min_usage`.
4. Com `interstitialEnabled=false`, inicie uma análise.
5. Esperado: interstitial **não** aparece; evento `interstitial_blocked_by_policy` é logado com `reason=interstitial_disabled`.
6. Com 5+ usos e `interstitialEnabled=true`, inicie análise.
7. Esperado: interstitial aparece normalmente.

### H) User properties de segmentação (Polish)
1. Após login/boot, verificar no Firebase DebugView:
   - `user_type`: `anonymous` ou `authenticated`
   - `install_age_days_bucket`: `0` / `1` / `2-3` / `4-6` / `7+`
   - `indication_code`: preenchido se usuário clicou em link de indicação
   - `is_premium`: `true` / `false`

## Flags de rollout (Remote Config)
Recomendado testar com:
- `guestAuthEnabled=true`
- `referralsEnabled=true`
- `usageRampEnabled=true`
- `watermarkEnabled=true`
- `interstitialEnabled=true`
- `interstitialMinUsageBeforeShowing=3`

## Evidências de validação
Após rodar o roteiro acima, registre aqui os resultados:

| Cenário | Data | Resultado | Observações |
|---------|------|-----------|-------------|
| A) Guest auto-login | | | |
| B) Tutorial | | | |
| C) Indicação Branch | | | |
| D) Referral count | | | |
| E) Limite + rampa | | | |
| F) Watermark | | | |
| G) Interstitial policy | | | |
| H) User properties | | | |

