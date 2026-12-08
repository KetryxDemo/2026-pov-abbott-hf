---
itemId: unit-cp-28
itemType: Software Item Spec
itemTitle: Clinician Session Timeout Unit
Software item type: Function
itemFulfills: KXITM1S6V5TPAG297MRHGQSK0N6VF11
---

# Clinician Session Timeout Unit

## Purpose

The Clinician Session Timeout Unit ends an authenticated clinician session
after a period of inactivity, so an unattended HeartMate Touch device does
not leave patient pump data or pump controls available to anyone nearby.

## Design description

The unit keeps a single inactivity timer per authenticated session. Any
clinician input - a tap, a scroll, or a confirmed dialog - resets the timer.
Background telemetry updates do not, because a screen that is only being
refreshed is not evidence that a clinician is present.

When the timer expires the unit clears the session token, discards any
step-up grant, and returns the app to the authentication screen. Unsaved
input on the current screen is discarded rather than submitted, so a timed
out session can never complete a pump parameter change.

The timeout length is a configuration value, not a constant in code, so the
approved value can be changed without a software change to this unit.

## Interfaces

- Consumes: clinician input events; session state from the authentication flow.
- Produces: session-expired event; navigation to the authentication screen.
