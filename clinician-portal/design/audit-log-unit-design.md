---
itemId: unit-cp-3
itemType: Software Item Spec
itemTitle: Pump Data Access Audit Log Unit
Software item type: Function
itemFulfills: KXITM3HK06FQ9BK9909M653RJY3AF5S
---

# Pump Data Access Audit Log Unit

## Purpose

The Pump Data Access Audit Log Unit records every clinician access to
patient pump data in the HeartMate Touch App, including Clinical screen
views, History screen log reviews and annotations, so there is an
accountable record of who viewed or acted on what data and when
(SWR-CP-5).

## Design description

The unit exposes `appendAuditLogEntry()`, called from both the log
retrieval path (via `logPumpDataAccess()`, capturing the accessed log
range) and the Clinician Annotation Panel on the History screen (every
saved note is treated as a pump data access event for audit purposes, in
addition to being a content write). Each entry captures clinician id,
patient id, an action label, a timestamp, and - where applicable - the
accessed log range.

This demo implementation deliberately illustrates FMEA-CP-4: the write
to the audit log endpoint is wrapped in a try/catch that swallows
failures rather than surfacing or retrying them. In a real
implementation this would be a defect, not a feature - it exists here so
the failure mode ("audit log write fails silently, losing the
access-accountability record") has a concrete line of code a reviewer
can point to, rather than being purely a paper risk-analysis entry.

The unit intentionally has no read path in this repository; audit log
review and export is treated as a separate reporting concern outside the
demo's scope.

## Interfaces

- Consumes: access events from the Pump Data Retrieval Unit (via
  `logPumpDataAccess`) and the Clinician Annotation Panel.
- Produces: POSTs to the application's audit-log endpoint (demo stub URL).

## Diagram

```mermaid
flowchart LR
    A[History screen log window loaded] --> L1[logPumpDataAccess]
    B[Annotation saved] --> L2[appendAuditLogEntry]
    L1 --> W[appendAuditLogEntry]
    L2 --> W
    W --> EP[Audit log endpoint]
    W -.on failure.-> SW[Swallowed - see FMEA-CP-4]
```
