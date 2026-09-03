---
itemId: unit-pca-3
itemType: Software Item Spec
itemTitle: Pull Scheduling Unit
Software item type: Function
itemFulfills: KXITM51063WVB4K94293EMHES97TA08, KXITM33E5B3FF8Y87T8E603K54ASSKC
---

# Pull Scheduling Unit

## Purpose

The Pull Scheduling Unit runs Event and Periodic Log pulls at
engineer-configured intervals and notifies the engineer when a job
completes, so that routine log collection and service-interval tracking
do not fall entirely on the engineer's memory (UN-4). It also retries a
pull that failed because the service session dropped.

## Design description

The unit has two independent scheduling rules. Scheduled log pulls
(SWR-PCA-2) start at the engineer-configured times against the
configured System Controller, with an illustrative default cadence of
once every 24 hours; the job queue itself is out of scope for this
repository. Service interval reminders (SWR-PCA-4) fire based on simple
elapsed-time service rules per item - illustrative default intervals of
90 days for a scheduled service check and 14 days for a log archive
sweep - rather than any usage-based model, since a usage-based model
would require clinical parameters this non-product tool does not have
access to.

A pull that fails because the Comms Layer service session dropped is
retried on a bounded backoff rather than reported as a completed job.
Retry exhaustion surfaces as Failed through the Retrieval Status Widget
Unit; it never silently resolves to Complete.

Both scheduling rules are deliberately simple, stateless calculations
(`shouldStartScheduledPull`, `shouldFireServiceIntervalReminder`) rather
than a persistent scheduler service, to keep this unit's behavior easy
to unit test against fixed timestamps. A calling layer (not modeled in
this repo) is expected to poll these functions on a periodic cadence and
surface notifications when they return true.

## Interfaces

- Consumes: engineer-configured pull schedules (source not modeled in
  this repo); last-service timestamps per service item (source not
  modeled in this repo).
- Consumes: service session state from the Comms Layer service channel,
  to decide whether a failed pull is retryable.
- Produces: boolean should-fire signals, consumed by the Utility Tool's
  notification layer (not modeled in this repo).

## Diagram

```mermaid
flowchart LR
    CFG[Engineer-configured schedule] --> SP[shouldStartScheduledPull]
    SP --> N1[Start Event and Periodic Log pull]
    N1 --> RES{Session dropped?}
    RES -->|yes| RT[Bounded retry]
    RES -->|no| DONE[Notify: pull complete]
    SVC[Last-service timestamp] --> SR[shouldFireServiceIntervalReminder]
    SR --> N2[Notify: service interval due]
```
