# Contract: Firestore schema

## installations/{installId}
Required fields:
- `installId`: string
- `installDate`: timestamp
- `createdAt`: timestamp (server)
- `platform`: string

Optional fields:
- `uid`: string
- `appVersion`: string
- `indicationCode`: string
- `attributedAt`: timestamp
- `attributionSource`: string
- `lastSeenAt`: timestamp

Rules:
- `indicationCode` is write-once (first-wins) per installId.

## usageLimitsByInstall/{installId}
Fields:
- `usageCount`: int
- `lastUsedDate`: timestamp (date-trunc)
- `rewarded`: bool
- `updatedAt`: timestamp (server)

Reset behavior:
- If `lastUsedDate < today` then reset usageCount=0 and rewarded=false.

## referral_stats/{indicationCode} _(future / optional)_
Fields:
- `installCount`: int
- `updatedAt`: timestamp

Source:
- **Not maintained by Cloud Functions** (skipped for now).
- Referral count is computed client-side via Firestore aggregation:
  `installations.where('indicationCode', ==, code).count().get()`
- This collection may be added later as a performance optimization to
  reduce aggregation query costs at scale.

## users/{uid} (existing)
Compatibility notes:
- Existing docs remain valid.
- For anonymous users, a minimal doc should exist to allow reading indicationCode and setting user properties.

