# Feature Specification: Guest Account Promotion

**Feature Branch**: `001-anonymous-promotion`  
**Created**: 2026-05-06  
**Status**: Draft  
**Input**: User description: "Acabei de implementar no app a funcionalidade de login anônimo... pensei em promover usuários anonimos no momento do registro para evitar de criar multiplos usuários."

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Register from Guest Without Losing Progress (Priority: P1)

As a user who started using the app as a guest, I want to create a full account without losing my current progress and history.

**Why this priority**: This protects the “guest-first value” strategy while enabling conversion to registered users with minimal friction.

**Independent Test**: Can be fully tested by starting as a guest, using core features, then completing registration and confirming the same in-app state remains available.

**Acceptance Scenarios**:

1. **Given** a user is in a guest session with existing in-app state, **When** they complete account registration, **Then** the guest session is promoted to a registered account and the user keeps their existing in-app state.
2. **Given** a user is in a guest session, **When** they start registration and cancel before completion, **Then** they remain a guest and no additional guest accounts are created.

---

### User Story 2 - Avoid Unnecessary Guest Account Creation (Priority: P2)

As a product owner, I want the app to avoid creating multiple guest accounts for the same installation through normal “logout / go to login / register” usage, so that the backend does not accumulate excessive guest accounts.

**Why this priority**: Prevents uncontrolled growth of guest accounts, reduces operational risk, and keeps analytics and user base cleaner.

**Independent Test**: Can be fully tested by repeating the sequences “go to login → back”, “logout → open login”, and “register” and checking that guest account creation does not spike.

**Acceptance Scenarios**:

1. **Given** a user is in a guest session, **When** they navigate to the login/registration area, **Then** the system keeps a single guest session until the user either promotes it or explicitly leaves it.
2. **Given** a user explicitly logs out of a guest session, **When** the logout completes, **Then** the system does not immediately create a new guest account as part of the same user action.

---

### User Story 3 - Safe Handling of Registration Conflicts (Priority: P3)

As a user, I want clear outcomes if I try to register with credentials that already exist, so I can continue without confusion.

**Why this priority**: Avoids churn and support requests during the highest-intent moment (registration).

**Independent Test**: Can be fully tested by attempting registration using credentials already tied to an existing account.

**Acceptance Scenarios**:

1. **Given** a guest user attempts to register using credentials that already belong to an existing account, **When** the system detects the conflict, **Then** the user is guided to sign in to the existing account without losing their current guest context.

### Edge Cases

- What happens when a guest user is offline during promotion/registration?
- What happens when the registration attempt is interrupted (app killed, network drop) mid-flow?
- What happens when a guest session has no meaningful user-generated state and the user logs out?
- How does the system behave if the user signs in on another device while still a guest here?

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: The system MUST allow a guest session to be promoted to a registered account without requiring the user to restart the app.
- **FR-002**: The system MUST preserve the user’s existing in-app state when promoting a guest session to a registered account.
- **FR-003**: The system MUST NOT create a new guest account as a side effect of the registration flow.
- **FR-004**: The system MUST minimize guest account creation during navigation to login/registration and during explicit logout actions.
- **FR-005**: If promotion fails (for example due to network or validation), the system MUST keep the user in their original guest session and allow retry.
- **FR-006**: If the user attempts to register with credentials already tied to an existing account, the system MUST provide a clear resolution path (sign in to existing account) without silently discarding the guest session.
- **FR-007**: The system MUST record measurable events for guest promotion attempts and outcomes (started/succeeded/failed/conflict) without collecting sensitive credential contents.

### Key Entities *(include if feature involves data)*

- **Guest Session**: A temporary user state that allows access before registration.
- **Registered Account**: A persistent user identity created via a registration method.
- **Promotion**: The process of converting a Guest Session into a Registered Account while preserving state.
- **Installation**: A single app installation context used for deduplication and measurement.
- **User State**: The set of user-related data and progress that must remain available across promotion.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: At least 90% of successful registrations that begin from a guest session result in a promoted account without creating an additional guest account.
- **SC-002**: Median number of guest accounts created per installation over 30 days is ≤ 1.2.
- **SC-003**: Guest-to-registered promotion completion rate is ≥ 95% under normal connectivity.
- **SC-004**: Support reports related to “lost progress after registration/login” decrease by at least 50% compared to the pre-change baseline.

## Assumptions

- Users can access meaningful app value as guests before registration.
- The product has at least one registration method available and a way to detect credential conflicts.
- The system can identify an installation (or equivalent) sufficiently to measure guest-account creation per installation.
- No new major screens are required; the change can be delivered within existing login/registration experiences.