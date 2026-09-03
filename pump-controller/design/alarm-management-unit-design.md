---
itemId: unit-pcf-3
itemType: Software Item Spec
itemTitle: Link Health Alarm Unit
Software item type: Function
itemFulfills: KXITM5FK6ZF5TRA85RR172M17E7NFN1
---

# Link Health Alarm Unit

## Purpose

The Link Health Alarm Unit detects sustained degraded-link conditions on
the wireless link between the HeartMate Touch tablet application and the
System Controller, and latches a Degraded Link notification that the
host application surfaces to the user (IFACE-PCF-2). It owns threshold
evaluation and the debounce timer, and it is the Comms Layer control for
HAZ-2 (a degraded or lost link that is not made visible to the user).

## Design description

The unit is fed the smoothed link quality score from the Link Quality
Estimation Unit at 1 Hz. On each update, it compares the score against
`DEGRADED_LINK_THRESHOLD` (illustrative value, expressed internally in
the same fixed-point score units the Link Quality Estimation Unit
publishes). A simple counter tracks consecutive seconds spent below
threshold; once that counter exceeds the debounce window (illustrative
10 seconds), the notification latches into
`LINK_STATE_DEGRADED`.

The debounce exists to avoid nuisance notifications from a brief,
transient dip in link quality (for example when the tablet is carried
across the room during a procedure) while still making a genuine
sustained degradation visible within a reasonable window. Once latched,
the state persists regardless of subsequent link quality readings until
explicitly acknowledged by the host application via
`link_health_acknowledge()`.

This unit reports on the communication link only. It never raises,
suppresses, clears or relays a clinical alarm: alarms about the pump
itself are raised by the System Controller and are shown to the
clinician on the Alarms screen of the HeartMate Touch App, independent
of anything this unit latches.

The threshold constant is a controlled requirement value, not an
implementation detail: it is the direct expression of SWR-PCF-3's
threshold-plus-debounce wording, and any change to that requirement is
expected to flow through as a change to this constant, with
corresponding re-verification of TC-PCF-3 and TC-SYS-2.

## Interfaces

- Consumes: smoothed link quality score from the Link Quality Estimation
  Unit, at 1 Hz.
- Produces: latched Degraded Link state, read by the host application
  notification surface (IFACE-PCF-2).
- Produces: (implicitly) the trigger for a link-state event on the
  clinical channel via the Telemetry Stream Unit.

## Diagram

```mermaid
flowchart TD
    F[Smoothed link quality score] --> C{Below DEGRADED_LINK_THRESHOLD?}
    C -->|yes| INC[Increment seconds-below counter]
    C -->|no| RST[Reset counter to 0]
    INC --> D{Counter > debounce window?}
    D -->|yes| LATCH[Latch LINK_STATE_DEGRADED]
    D -->|no| WAIT[Continue monitoring]
    LATCH --> UI[Degraded Link notification in host application]
    ACK[Host application acknowledge] --> CLEAR[Clear latch + reset counter]
    LATCH -.-> ACK
```
