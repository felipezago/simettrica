# Quickstart: Guest Account Promotion

## Prerequisites

- Flutter SDK installed
- Firebase configured for Android/iOS (already present in this repo)

## Key toggles

- Remote Config: `guestAuthEnabled`
  - `true`: auto guest sign-in may happen (unless suppressed locally)
  - `false`: app should fall back to login

## Commands

- Analyze: `flutter analyze`
- Format check/fix: `dart format .`
- Tests: `flutter test`

## Manual test checklist

### 1) Guest → Register (promotion)

1. Fresh install or clear app data.
2. Open the app and confirm it enters as guest.
3. Use some core flows that write data under the current `uid` (any existing flow that persists to `users/{uid}` or related collections).
4. Go to Sign Up and register with a new email.

**Expected**:
- Registration succeeds without creating a second user session.
- App stays logged in and shows authenticated state.
- Previously created data remains available.

### 2) Guest → Register with existing email (conflict)

1. Start as guest.
2. Attempt to register using an email already registered.

**Expected**:
- Clear error shown.
- User can choose to go to login.
- Guest session is not silently discarded.

### 3) Explicit logout should not create new guest immediately

1. Log in with a registered account.
2. Tap logout.

**Expected**:
- App shows the login screen.
- It does not automatically sign in as guest as part of the same action.

### 4) Continue as guest after logout

1. From login screen, tap “Continue as guest”.

**Expected**:
- Guest session is created and user can proceed.

## Observability

- Verify analytics events for promotion attempts and outcomes.
- Ensure events do not include sensitive data.
