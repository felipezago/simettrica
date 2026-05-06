# Tasks: Guest Account Promotion

**Input**: Design documents from `specs/001-anonymous-promotion/`  
**Prerequisites**: `plan.md` (required), `spec.md` (required), `research.md`, `data-model.md`, `contracts/`, `quickstart.md`

**Tests**: Not explicitly requested in the specification. Add/adjust tests only if implementation introduces isolated, testable logic.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Can run in parallel (different files, no dependencies)
- **[Story]**: Which user story this task belongs to (US1, US2, US3)
- Include exact file paths in descriptions

---

## Phase 1: Setup (Shared Infrastructure)

**Purpose**: Confirm prerequisites and prepare shared constants.

- [x] T001 Confirm `shared_preferences` dependency exists in pubspec.yaml (add if missing)
- [x] T002 Run baseline checks: `dart format .`, `flutter analyze`, `flutter test` and record any pre-existing failures in specs/001-anonymous-promotion/quickstart.md

---

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: Shared building blocks used across all stories.

- [x] T003 Create guest auto-signin suppression store in lib/data/services/guest_auto_signin_suppression_store.dart (wrap SharedPreferences key `guest_auto_signin_suppressed`)
- [x] T004 [P] Add analytics helpers for guest promotion and suppression in lib/data/services/analytics_service.dart (events from specs/001-anonymous-promotion/contracts/README.md)
- [x] T005 [P] Extend Firebase error mapping to include credential-link conflicts in lib/core/exceptions/firebase_error_handler.dart (e.g., map `credential-already-in-use` → existing localized message)

**Checkpoint**: Foundational utilities are available to user story code.

---

## Phase 3: User Story 1 - Register from Guest Without Losing Progress (Priority: P1) 🎯 MVP

**Goal**: Promote an anonymous Firebase user into a registered account without changing UID or losing data.

**Independent Test**: Start app as guest, create data tied to the current `uid`, register with email/password, confirm `uid` stays the same and data remains.

- [x] T006 [US1] Update registration to promote guest via credential linking in lib/data/services/user_service.dart (when `currentUser?.isAnonymous == true`, link credential instead of `createUserWithEmailAndPassword`)
- [x] T007 [US1] After successful promotion, upsert Firestore profile for the SAME uid in lib/data/services/user_service.dart (set `isAnonymous=false`, persist `name/email/preferredLang/indicationCode`)
- [x] T008 [US1] Ensure registration does not sign out or create a second auth session on failures in lib/data/services/user_service.dart
- [x] T009 [P] [US1] Clear suppression flag on successful registration/promotion via lib/data/services/guest_auto_signin_suppression_store.dart (invoked from lib/features/user/pages/signup_page.dart or provider layer)
- [x] T010 [US1] Validate UI flow remains single-root (avoid nested RootPage) by keeping existing navigation strategy in lib/features/user/pages/signup_page.dart

**Checkpoint**: Guest→Register preserves UID and app state.

---

## Phase 4: User Story 2 - Avoid Unnecessary Guest Account Creation (Priority: P2)

**Goal**: Explicit logout returns user to login without immediately auto-creating a new anonymous user.

**Independent Test**: Log in (registered), logout, verify app shows LoginPage and does not auto sign-in anonymously; then choose “Continue as guest” and verify guest sign-in happens.

- [x] T011 [US2] Set suppression flag on explicit logout in lib/features/user/providers/user.provider.dart (before/around calling lib/data/services/user_service.dart `signOut()`)
- [x] T012 [US2] Make AuthGate respect the suppression flag in lib/main.dart (if suppressed, skip `_ensureGuestSignin()` and render LoginPage)
- [x] T013 [P] [US2] Clear suppression flag on successful login in lib/features/user/pages/login_page.dart (after login success / before popping to root)
- [x] T014 [P] [US2] Clear suppression flag on "Continue as guest" in lib/features/user/pages/login_page.dart and/or lib/features/user/providers/user.provider.dart
- [x] T015 [US2] Add best-effort analytics when auto guest sign-in is suppressed in lib/main.dart (use lib/data/services/analytics_service.dart)

**Checkpoint**: Logout does not create extra anonymous users.

---

## Phase 5: User Story 3 - Safe Handling of Registration Conflicts (Priority: P3)

**Goal**: If guest promotion fails due to existing credentials, user gets a clear outcome and can sign in.

**Independent Test**: Start as guest, attempt to register with an already-registered email, confirm: error is localized, guest session remains active, and user can proceed to login.

- [x] T016 [US3] Detect and classify conflict errors during guest promotion in lib/data/services/user_service.dart (handle Firebase codes like `email-already-in-use`, `credential-already-in-use`)
- [x] T017 [US3] Log promotion conflict/success/failure events in lib/data/services/analytics_service.dart from within lib/data/services/user_service.dart (no sensitive params)
- [x] T018 [US3] Ensure conflict handling does not discard guest session (no signOut, no delete of current user) in lib/data/services/user_service.dart
- [x] T019 [US3] Confirm SignupPage surfaces conflict clearly (snackbar is acceptable) and keeps the existing "go to login" path in lib/features/user/pages/signup_page.dart

---

## Phase 6: Polish & Cross-Cutting Concerns

**Purpose**: Validation, cleanup, and documentation alignment.

- [x] T020 [P] Update quickstart verification steps if implementation details changed in specs/001-anonymous-promotion/quickstart.md
- [x] T021 Run `dart format .`, `flutter analyze`, `flutter test` and fix ONLY issues caused by the new changes (note final status in specs/001-anonymous-promotion/quickstart.md)
- [x] T022 Validate manual scenarios in specs/001-anonymous-promotion/quickstart.md and confirm analytics events fire (no sensitive data)

---

## Dependencies & Execution Order

### Phase Dependencies

- **Setup (Phase 1)**: Start immediately
- **Foundational (Phase 2)**: Depends on Setup
- **User Stories (Phase 3+)**: Depend on Foundational
- **Polish (Phase 6)**: Depends on desired user stories

### User Story Dependencies

- **US1 (P1)**: Starts after Phase 2
- **US2 (P2)**: Starts after Phase 2 (independent, but benefits from T003)
- **US3 (P3)**: Starts after Phase 2, and typically after US1 because it is primarily about promotion conflict paths

### Parallel Opportunities

- [P] tasks can run in parallel once their prerequisites are met:
  - Phase 2: T004 and T005 in parallel
  - US1: T009 can be done in parallel with T006–T008 once T003 exists
  - US2: T013 and T014 can be done in parallel after T011/T012 depending on chosen wiring

---

## Parallel Example: User Story 2

Workstreams that can be executed concurrently after Foundational:

- Task: "Set suppression flag on explicit logout in lib/features/user/providers/user.provider.dart"
- Task: "Make AuthGate respect suppression flag in lib/main.dart"
- Task: "Clear suppression flag on successful login in lib/features/user/pages/login_page.dart"

---

## Parallel Example: User Story 1

After Foundational (T003–T005):

- Task: "Update registration to promote guest via credential linking in lib/data/services/user_service.dart"
- Task: "Clear suppression flag on successful registration/promotion via lib/data/services/guest_auto_signin_suppression_store.dart"

---

## Parallel Example: User Story 3

After US1 promotion flow exists:

- Task: "Extend Firebase error mapping to include credential-link conflicts in lib/core/exceptions/firebase_error_handler.dart"
- Task: "Log promotion conflict/success/failure events in lib/data/services/analytics_service.dart from within lib/data/services/user_service.dart"
