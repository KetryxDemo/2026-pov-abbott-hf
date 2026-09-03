---
itemId: unit-pca-2
itemType: Software Item Spec
itemTitle: Diagnostics Summary Unit
Software item type: Function
itemFulfills: KXITM3BEJQSSXXK9DDAB75JF7N975ME, KXITM7MAS4TDBB79ZKA27G6V4R6JCM4
---

# Diagnostics Summary Unit

## Purpose

The Diagnostics Summary Unit gives the service engineer a session-health
summary over retrieved logs - sample counts, gaps and reconnect events -
for engineering triage (SWR-PCA-3). It is explicitly non-clinical, is
not used for any clinical decision, and exposes no clinical value or
interpretation that would require a clinician.

## Design description

The unit counts what the retrieval job itself produced and maps the
session flag from the Comms Layer service channel directly to one of
exactly two summary messages: "Session healthy" or "Review retrieval
session". There is no graduated scoring here, unlike the progress
mapping in the Retrieval Status Widget Unit - the summary message is
intentionally coarse and binary, to avoid any appearance of diagnosis or
trend analysis of the device happening inside a non-product tool. If the
session flag is anything other than "Nominal", the unit always shows the
same "Review retrieval session" message rather than trying to
characterize how serious the underlying condition is.

The counts it reports are properties of the retrieval, not of the
patient: number of records read, number of missing intervals in the
retrieved window, and number of reconnects observed during the session.

This is the second half of the SWR-PCA-5 enforcement pattern shared with
the Retrieval Status Widget Unit: the unit has no code path that could
consume clinical data, because the only data source available to it -
the service channel - never carries any. Version 1.1 (v1, shipped)
covers this single-flag mapping; the v2 comparison view planned for
TASK-PCA-3 adds a historical view of past session summaries but does not
change what data feeds it.

## Interfaces

- Consumes: `ServiceSessionStatus.sessionFlag` and retrieval counters
  from `serviceChannelClient.ts`.
- Produces: rendered session-health summary ("Session healthy" /
  "Review retrieval session") plus record, gap and reconnect counts in
  the Utility Tool UI.

## Diagram

```mermaid
flowchart LR
    SC[Service channel] --> C[fetchServiceSessionStatus]
    C --> F{sessionFlag}
    F -->|Nominal| S[Message: Session healthy]
    F -->|Attention or Failed| A[Message: Review retrieval session]
    C --> CNT[Record count, gap count, reconnect count]
```
