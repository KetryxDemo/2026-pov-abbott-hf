---
itemId: unit-cp-21
itemType: Software Item Spec
itemTitle: Alarm History Retrieval Unit
Software item type: Function
itemFulfills: KXITM5WGEHX7PA29SQ89RKH6GTGXSK3
---

# Alarm History Retrieval Unit

## Purpose

The Alarm History Retrieval Unit assembles the list of alarms raised by
the connected System Controller so a clinician can review what happened
between visits without pulling the controller log by hand. It backs the
alarm history list on the clinic review screen.

## Design description

The unit exposes `fetchAlarmHistory()`, parameterised by patient id and
a window. The window is clamped to 30 days: a caller asking for more
receives the most recent 30 days, and the clamp happens here rather than
in the view so that every consumer sees the same bound.

Rows are returned newest first. Ordering is applied after the merge of
stored and newly retrieved alarms, not per source, because a controller
that was offline at the last sync can deliver older alarms late and they
must still land in their true position.

Each row carries the raise timestamp, the alarm severity as reported by
the controller, and the acknowledgement state. The unit does not derive
or re-grade severity - it reports what the controller recorded.

## Interfaces

- Consumes: alarm records from the telemetry retrieval path.
- Produces: `AlarmHistoryRow[]`, newest first, bounded to 30 days.

## Diagram

```mermaid
flowchart LR
    call["fetchAlarmHistory<br/>(patientId, window)"] --> clamp["Clamp window<br/>to 30 days"]
    clamp --> merge["Merge stored and<br/>late-arriving alarms"]
    merge --> sort["Order newest first"]
    sort --> rows["AlarmHistoryRow[]"]
```
