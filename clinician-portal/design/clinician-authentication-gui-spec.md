---
itemId: gui-cp-2
itemType: Software Item Spec
itemTitle: Clinician Authentication Screen GUI Spec
Software item type: Interface
itemFulfills: KXITM2KM39STRGH9G1S09048RD408HF
---

# Clinician Authentication Screen GUI Spec

## Component

The authentication screen a clinician passes through before any patient
pump data is displayed on the tablet. Covers credential entry, the
second-factor prompt, session restore, and the failure and lockout
states.

## Layout

```mermaid
flowchart TB
    CRED[Credential entry] --> MFA[Second-factor prompt]
    MFA -->|accepted| CLIN[Clinical screen]
    MFA -->|rejected| FAIL[Failure state with retry]
    FAIL -->|repeated failures| LOCK[Lockout state]
```

## Behavior

| Element | Required behavior | Satisfies |
| --- | --- | --- |
| Credential entry | Accepts clinician credentials. No pump data is present anywhere on the screen before authentication completes. | Require MFA before displaying patient pump data |
| Second-factor prompt | Always presented. It cannot be skipped, deferred, or remembered across sessions. | Require MFA before displaying patient pump data |
| Session restore | A session restored after the tablet app is backgrounded re-enters this screen. A restored session is never treated as an authenticated one. | Require MFA before displaying patient pump data |
| Failure state | States that authentication failed without revealing which factor was wrong. | Require MFA before displaying patient pump data |
| Lockout state | After repeated failures, entry is blocked and the event is written to the audit log. | Require MFA before displaying patient pump data |

## Notes

The screen is a risk control surface, not a convenience feature. The
"cannot be remembered across sessions" rule exists so a tablet shared
between clinicians in the hospital cannot become an unauthenticated path
to patient pump data.
