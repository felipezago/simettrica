# Data Model: Guest-first + Indicação + Anti-abuso por instalação

## Visão geral
Este feature introduz uma “identidade de instalação” como primeira classe para:
- controle de uso (anti-abuso),
- atribuição de indicação (embaixadoras),
- contagem de referredUsers baseada em instalações.

> Nota: nomes finais de coleções devem respeitar convenções atuais do projeto; abaixo é o contrato recomendado.

## Entidades (Firestore)

### 1) Installation (`installations/{installId}`)
**Chave**
- `installId` (string, docId) — id estável por instalação.

**Campos**
- `installId` (string) — redundante para debug.
- `installDate` (timestamp) — primeira data/hora da instalação (source of truth preferencial = local persistido + enviado uma vez).
- `createdAt` (timestamp, serverTimestamp) — criação do doc.
- `lastSeenAt` (timestamp, serverTimestamp) — heartbeat opcional.
- `platform` (string: `android|ios|unknown`).
- `appVersion` (string, opcional).
- `uid` (string, opcional) — Firebase Auth UID atual (anônimo ou não). Pode mudar se a app permitir login em outra conta; preferir manter e atualizar.

**Atribuição de indicação**
- `indicationCode` (string, opcional) — código atribuído (primeiro vence).
- `attributedAt` (timestamp, opcional)
- `attributionSource` (string, ex.: `branch`)

**Regras / invariantes**
- `indicationCode` é setado no máximo uma vez (primeiro vence).
- Se o client receber um novo code e já existir `indicationCode` no doc, não sobrescrever.

### 2) Usage Limit by Install (`usageLimitsByInstall/{installId}`)
**Chave**
- docId = `installId`.

**Campos**
- `usageCount` (int) — usos no dia corrente.
- `lastUsedDate` (timestamp date-trunc) — data (yyyy-mm-dd) do último uso.
- `rewarded` (bool) — se já assistiu rewarded hoje.
- `updatedAt` (timestamp, serverTimestamp)

**Regras**
- Se `lastUsedDate < today` → reset.
- `canUse` compara `usageCount < effectiveMaxUsageLimit(daysSinceInstall)`.

### 3) Referral Stats (`referral_stats/{indicationCode}`)
**Chave**
- docId = `indicationCode`.

**Campos**
- `installCount` (int)
- `updatedAt` (timestamp)

**Fonte de verdade**
- Derivado de `installations` onde `indicationCode == code`.
- Atualizado por Cloud Function idempotente.

### 4) User Profile (`users/{uid}`) (existente; ajustes)
**Campos existentes** (ex.: `indicationCode`, `symmetrySettings` etc.)

**Novos campos sugeridos (opcionais)**
- `isAnonymous` (bool) — para depuração/segmentação.
- `installId` (string) — ponte para `installations/{installId}`.
- `indicationCode` (string) — mantido para compatibilidade e para paywall.

**Observações**
- Para guest, criar doc mínimo para permitir ler `indicationCode` via `UserProvider` sem falhas.
- Para usuários existentes, manter compatibilidade; não remover campos.

## Entidades locais (SharedPreferences)

### A) Installation Local State
- `installId` (string)
- `installDateMs` (int, epoch ms)

### B) Referral / Indication Local State
- `pendingIndicationCode` (string?) — capturado do Branch e aguardando atribuição.
- `attributedIndicationCode` (string?) — code efetivamente atribuído (opcional, pode ser derivado do Firestore).

## Derived values

### `daysSinceInstall`
$$\text{daysSinceInstall} = \left\lfloor\frac{\text{now} - \text{installDate}}{24\text{h}}\right\rfloor$$

### `effectiveMaxUsageLimit`
- Base: `maxUsageLimit` (Remote Config).
- Ramp: tabela por dia (Remote Config) define `limitForDay(d)`.
- `effectiveMaxUsageLimit = max(maxUsageLimit, limitForDay(daysSinceInstall))` (ou, alternativamente, `limitForDay` já inclui o valor final).

