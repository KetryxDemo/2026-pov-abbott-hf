---
itemId: unit-cp-24
itemType: Software Item Spec
itemTitle: Clinician Identity Change Unit
Software item type: Security
itemFulfills: KXITM41SNZHVS8Q8VRTHZ6V01AY1DN5
---

# Clinician Identity Change Unit

## Purpose

The Clinician Identity Change Unit detects that the active clinician has
changed during a session, so that a tablet handed from one clinician to
another cannot carry the first clinician's authority into a therapy
change.

## Design description

The unit records the clinician identity associated with the most recent
successful step-up authentication. On every parameter change attempt it
compares the current active identity against that record.

A mismatch invalidates the cached step-up grant before the guard in the
Step-Up Authentication Unit is evaluated, so the guard then sees no
fresh authentication and prompts. Ordering matters here - clearing after
the guard would let exactly one change through on the wrong identity.

Identity comparison is on the stable account identifier, not the display
name, because two clinicians can share a display name and a renamed
account is still the same person.

## Interfaces

- Consumes: active clinician identity from the application identity provider.
- Consumes: the identity recorded against the current step-up grant.
- Produces: an invalidation signal to the step-up grant store.

## Diagram

```mermaid
flowchart LR
    attempt["Parameter change<br/>attempted"] --> compare{"Active identity ==<br/>identity on grant?"}
    compare -- "yes" --> guard["Step-up guard<br/>evaluates normally"]
    compare -- "no" --> clear["Invalidate grant"]
    clear --> guard
```
