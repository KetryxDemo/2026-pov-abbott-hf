---
itemId: unit-cp-23
itemType: Software Item Spec
itemTitle: Alarm History Export Unit
Software item type: Function
itemFulfills: KXITM1Z3KFV93048Q7AMS32ZXE15CWX
---

# Alarm History Export Unit

## Purpose

The Alarm History Export Unit adds the alarm history to the offline
performance export so the alarm record travels with the rest of the
clinic record rather than being transcribed separately.

## Design description

The unit contributes an alarm history block to the export assembled by
the Performance Data Export Unit. It is invoked for the same window the
export was parameterised with, so the alarms in the file always match
the samples in the file.

The exported fields are the ones shown on screen - raise timestamp,
severity and acknowledgement state. Keeping the two sets identical is
deliberate: a reviewer comparing the file against the screen should not
have to reconcile two different shapes of the same record.

The block is emitted even when empty, as a header with no rows. An
absent block cannot be distinguished from an export that predates this
unit, whereas an empty one states plainly that there were no alarms.

## Interfaces

- Consumes: `AlarmHistoryRow[]` for the exported window.
- Produces: the alarm history block appended to the CSV export stream.

## Diagram

```mermaid
sequenceDiagram
    participant EX as Performance Data Export Unit
    participant AH as Alarm History Export Unit
    participant AR as Alarm History Retrieval Unit
    EX->>AH: buildAlarmBlock(patientId, range)
    AH->>AR: fetchAlarmHistory(patientId, range)
    AR-->>AH: alarm rows
    AH-->>EX: alarm history block (header always emitted)
```
