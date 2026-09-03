---
itemId: unit-pca-1
itemType: Software Item Spec
itemTitle: Retrieval Status Widget Unit
Software item type: Function
itemFulfills: KXITM3XVHX0BDR996TT6DW1TQW9WWH6, KXITM7MAS4TDBB79ZKA27G6V4R6JCM4
---

# Retrieval Status Widget Unit

## Purpose

The Retrieval Status Widget Unit gives the service engineer a
plain-language retrieval status (Idle / Retrieving / Complete / Failed)
derived from the Comms Layer service channel, without requiring any
clinical interpretation, satisfying UN-3 (plain-language status for the
engineering and service user). It renders session state only and
performs no clinical interpretation.

## Design description

The widget fetches the current service session state from the System
Controller Telemetry Interface's service channel via
`serviceChannelClient.ts`, and maps the returned job progress value and
coarse session flag to one of four plain-language labels. The mapping
deliberately gives the service channel's own "Failed" session flag
priority over the progress-based thresholds, since the flag reflects the
Comms Layer's own judgment about the session and should not be
second-guessed by a simpler progress cutoff on the tool side.

This unit is also one half of the classification-boundary control for
SWR-PCA-5 ("no clinical data surfaced"): the `ServiceSessionStatus` type
it consumes has no field capable of carrying speed, estimated flow,
power, pulsatility index or alarm data in the first place, so there is
no code path in this widget that could leak clinical data even by
mistake. The enforcement lives one layer down, in the shared service
channel client and, ultimately, in the service channel contract itself.

## Interfaces

- Consumes: `ServiceSessionStatus` (job progress, session flag) from
  `serviceChannelClient.ts`.
- Produces: rendered plain-language retrieval label (Idle / Retrieving /
  Complete / Failed) in the Utility Tool UI.

## Diagram

```mermaid
flowchart LR
    SC[Service channel] --> C[fetchServiceSessionStatus]
    C --> M{sessionFlag == Failed?}
    M -->|yes| L1[Label: Failed]
    M -->|no| P{job progress}
    P -->|not started| L2[Label: Idle]
    P -->|in progress| L3[Label: Retrieving]
    P -->|all pages read| L4[Label: Complete]
```
