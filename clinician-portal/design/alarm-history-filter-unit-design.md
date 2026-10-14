---
itemId: unit-cp-22
itemType: Software Item Spec
itemTitle: Alarm History Filter Unit
Software item type: Function
itemFulfills: KXITM0P6GJ515V09GYR98QDM42B4WXP
---

# Alarm History Filter Unit

## Purpose

The Alarm History Filter Unit narrows the alarm history to a chosen
severity so a clinician reviewing hazard alarms is not reading past
advisory noise.

## Design description

The unit exposes `applySeverityFilter()`, taking the rows produced by
the Alarm History Retrieval Unit and a selected severity set. Filtering
is applied to the retrieved rows rather than pushed into the query, so
changing the filter never triggers another controller read and the
visible set always comes from one consistent retrieval.

The selection persists for the duration of the session and is cleared on
session end. It is deliberately not persisted across sessions: a filter
a clinician cannot see the origin of is a way to miss an alarm.

An empty selection means no filtering, not an empty list. The unit
returns the unfiltered rows in that case so the screen can never render
blank because of filter state alone.

## Interfaces

- Consumes: `AlarmHistoryRow[]` from the Alarm History Retrieval Unit.
- Consumes: the selected severity set from the filter control.
- Produces: the filtered `AlarmHistoryRow[]` for rendering.

## Diagram

```mermaid
flowchart LR
    rows["AlarmHistoryRow[]"] --> check{"Severity set<br/>empty?"}
    check -- "yes" --> all["Return all rows"]
    check -- "no" --> filter["Keep rows whose severity<br/>is in the set"]
    filter --> out["Filtered rows"]
```
