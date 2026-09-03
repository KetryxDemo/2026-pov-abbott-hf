---
itemId: unit-cp-5
itemType: Software Item Spec
itemTitle: Alarm Acknowledgement Logging Unit
Software item type: Safety
itemFulfills: KXITM161K80B3SG81YSYECGHBJ494AZ
---

# Alarm Acknowledgement Logging Unit

## Purpose

The Alarm Acknowledgement Logging Unit records the fact that a clinician
acknowledged an active alarm on the Alarms screen, so that the
acknowledgement is reconstructable after the fact. It exists to satisfy
the alarm acknowledgement audit requirement and is treated as
safety-related because the record is the only evidence that a clinician
saw and dismissed an alarm condition raised by the System Controller.

## Design description

The unit exposes `recordAcknowledgement()`, invoked by the Alarms screen
when a clinician dismisses an entry in the Active Alarms list. It writes
a single immutable entry containing the acknowledging user id, the alarm
identifier, the reporting System Controller, and the acknowledgement
timestamp taken from the application server clock rather than the tablet
clock.

Entries are append-only. The unit exposes no update or delete path, and
a write failure is surfaced to the caller rather than swallowed - an
alarm that cannot be recorded as acknowledged must not appear
acknowledged on the Alarms screen.

The entry schema deliberately carries only the fields the requirement
names. Additional operator context is out of scope here and belongs to
the general pump data access log handled by the Pump Data Access Audit
Log Unit.

## Interfaces

- Consumes: acknowledgement events from the Alarms screen.
- Produces: append-only audit entries in the application audit store.

## Diagram

```mermaid
flowchart LR
    alarm["Alarm raised on<br/>the Alarms screen"] --> ack["Clinician<br/>acknowledges"]
    ack --> unit["Alarm Acknowledgement<br/>Logging Unit"]
    unit --> store[("Append-only<br/>audit store")]
    unit -- "write failure" --> err["Surface error;<br/>alarm stays unacknowledged"]
```
