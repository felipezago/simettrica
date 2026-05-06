# Data Model: Guest Account Promotion

**Feature**: `specs/001-anonymous-promotion/spec.md`

## Entities

### 1) Firebase Auth User

**Identifier**: `uid`  
**Relevant fields (runtime)**:
- `isAnonymous` (bool)
- `email` (string?)
- `displayName` (string?)
- `emailVerified` (bool)

**State transitions**:
- Guest session: `isAnonymous=true`
- Promotion: same `uid`, transitions to `isAnonymous=false` after linking credentials

### 2) Firestore: `users/{uid}` (UserProfile)

**Purpose**: app-level profile and settings.

**Key fields (existing)**:
- `uid` (string)
- `name` (string?)
- `email` (string)
- `preferredLang` (locale)
- `indicationCode` (string?)
- `isAnonymous` (bool)
- `symmetrySettings` (object)

**Rules for this feature**:
- When promoted, `users/{uid}` MUST be updated for the same `uid`.
- `isAnonymous` SHOULD be set to `false` after promotion.
- If the document does not exist (guest-first), the app already creates a minimal profile; promotion should enrich it rather than creating a new UID.

### 3) Local Persistence (SharedPreferences)

**Key**: `guest_auto_signin_suppressed` (bool)

**Meaning**:
- `true`: do not auto sign-in guest in `AuthGate`; show login screen instead.
- `false`/missing: allow guest auto sign-in if Remote Config `guestAuthEnabled` is enabled.

**Lifecycle**:
- Set to `true` on explicit logout.
- Cleared on successful login, successful promotion/registration, or when user chooses “Continue as guest”.

## Derived Measurements (Analytics)

Events (names indicative; see contracts):
- `guest_promotion_started`
- `guest_promotion_succeeded`
- `guest_promotion_failed`
- `guest_promotion_conflict`
- `guest_auto_signin_suppressed`

No sensitive parameters should be logged.
