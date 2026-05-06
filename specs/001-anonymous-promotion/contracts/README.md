# Contracts: Guest Account Promotion

This feature does not expose public external APIs.

## Internal contracts (stability expectations)

### SharedPreferences keys

- `guest_auto_signin_suppressed`: boolean flag used to suppress automatic guest sign-in after explicit logout.

### Analytics events

Event names are treated as stable identifiers for dashboards.

- `guest_promotion_started`
- `guest_promotion_succeeded`
- `guest_promotion_failed`
- `guest_promotion_conflict`
- `guest_auto_signin_suppressed`

**Constraints**:
- Do not log email or password.
- Prefer boolean flags + enum-like error codes.
