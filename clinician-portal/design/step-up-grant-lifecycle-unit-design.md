---
itemId: unit-cp-25
itemType: Software Item Spec
itemTitle: Step-Up Grant Lifecycle Unit
Software item type: Security
itemFulfills: KXITM1T1XE97GBM8VJRV8MF88DV91WH
---

# Step-Up Grant Lifecycle Unit

## Purpose

The Step-Up Grant Lifecycle Unit owns the lifetime of a step-up
authentication grant, including clearing it when a session is restored.
A restored session carries no evidence that the same clinician is still
present, so the grant must not survive it.

## Design description

The unit holds the grant in memory only. It is never written to the
session store or to disk, which is what makes restoration safe by
construction rather than by remembering to clear it.

Restoration from background, from a cold start, and from an app update
all arrive through the same restore hook, and the hook clears the grant
unconditionally. There is no fast path for a short background interval -
a grant that survives thirty seconds of backgrounding is a grant that
survives a handover in a corridor.

The unit also expires a grant once the step-up window elapses, and once
a parameter change consumes it. A grant is single use.

## Interfaces

- Consumes: session restore events from the application lifecycle.
- Consumes: invalidation signals from the Clinician Identity Change Unit.
- Produces: grant state read by the Step-Up Authentication Unit guard.

## Diagram

```mermaid
stateDiagram-v2
    [*] --> NoGrant
    NoGrant --> Granted: step-up satisfied
    Granted --> NoGrant: parameter change consumes grant
    Granted --> NoGrant: step-up window elapses
    Granted --> NoGrant: session restored
    Granted --> NoGrant: clinician identity changed
```
