# Research: Guest Account Promotion

**Feature**: `specs/001-anonymous-promotion/spec.md`  
**Date**: 2026-05-06

## Decisions

### 1) Promote guest via credential linking (keep same UID)

**Decision**: When the current Firebase user is anonymous, registration will use credential linking (upgrade) instead of creating a new Firebase Auth user.

**Rationale**:
- Keeps the same `uid`, which is the simplest way to preserve all user data tied to the guest identity.
- Avoids orphaned anonymous accounts created during the “guest → register” conversion.
- Reduces risk of needing cross-UID data migration/merge.

**Alternatives considered**:
- **Create a new account then migrate data**: high complexity and error-prone (data merge rules, partial failures, offline).
- **Always sign out guest before registering**: guarantees creation of new anonymous accounts later via auto-signin and loses continuity.

### 2) Avoid auto-creating a new guest after explicit logout

**Decision**: Introduce a persisted flag (SharedPreferences) that suppresses automatic guest sign-in after an explicit logout.

**Rationale**:
- “Logout” is an explicit user intent to return to login, not to immediately create a new guest.
- Prevents repeated anonymous user creation in sequences like logout → AuthGate → auto guest sign-in.
- Preserves the existing guest-first behavior for first-time opens, while giving predictable behavior after logout.

**Alternatives considered**:
- **Delete anonymous user on logout**: helps reduce database growth but still creates new guests repeatedly; also can fail offline.
- **Remote Config only**: too coarse; needs per-installation/local state.

### 3) Handle credential conflicts explicitly

**Decision**: If linking fails due to email already being in use, the UI should present a clear message and route the user to sign in, while keeping the guest session until the user chooses to proceed.

**Rationale**:
- Avoids silent state loss.
- Keeps the flow understandable at the highest-intent moment.

**Alternatives considered**:
- **Auto sign-in to existing account on conflict**: can unexpectedly discard the current guest session.

## Open Questions

- None required to proceed with implementation planning.

## Notes

- Telemetry must avoid sensitive data: do not log email or password; log only outcome codes and whether `uid` was preserved.
