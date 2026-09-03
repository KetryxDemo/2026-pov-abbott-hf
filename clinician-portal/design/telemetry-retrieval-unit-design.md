---
itemId: unit-cp-1
itemType: Software Item Spec
itemTitle: Pump Data Retrieval Unit
Software item type: Function
itemFulfills: KXITM4BDXAA3SJZ8C0A1SDZA0R8FNN0
---

# Pump Data Retrieval Unit

## Purpose

The Pump Data Retrieval Unit is the HeartMate Touch App's client for the
Comms Layer telemetry channel to the System Controller. It requests
speed, estimated flow, pulsatility index and power samples plus the
requested Event and Periodic Log window for a selected patient, so the
rest of the app never talks to the Comms Layer session directly.

## Design description

The unit exposes a single retrieval entry point, `fetchLogWindow()`,
parameterized by patient id and a window length in days (illustrative
default 90, per SWR-CP-1). It calls the Clinical Channel operation
described in `api-spec.yaml` and returns a typed array of samples
containing speed in rpm, estimated flow in LPM, power in watts and
pulsatility index - the same fields the Comms Layer's Telemetry Stream
Unit republishes on that channel after decoding them from the System
Controller.

A secondary responsibility is freshness detection: `isStale()` compares
the timestamp of the most recent retrieved sample against a caller-
supplied max-age threshold. This exists to support TASK-CP-3 (the
freshness/data-age badge added to close FMEA-CP-3, where a stale log
window could otherwise be displayed to a clinician with no indication it
was stale). The unit does not decide on its own how staleness should be
communicated on screen - that decision belongs to the Periodic Log Chart
Rendering Unit, which consumes this helper.

Error handling is intentionally simple for this demo: a non-2xx response
throws, and callers are expected to handle retrieval failure themselves
rather than the unit silently returning partial or empty data. A session
that has been declared lost by the Comms Layer surfaces here as a
retrieval failure, never as an empty log window.

## Interfaces

- Consumes: System Controller Telemetry Interface - Clinical Channel, via
  the Comms Layer session (see `api-spec.yaml`).
- Produces: `ClinicalTelemetrySample[]`, consumed by the Periodic Log
  Chart Rendering Unit.
- Produces: staleness boolean, consumed by the Periodic Log Chart
  Rendering Unit for the data-age badge.

## Diagram

```mermaid
sequenceDiagram
    participant PC as Periodic Log Chart Rendering Unit
    participant PR as Pump Data Retrieval Unit
    participant CL as Comms Layer (Clinical Channel)
    PC->>PR: fetchLogWindow(patientId, 90)
    PR->>CL: GET /clinical/patients/{id}/periodic-log?days=90
    CL-->>PR: ClinicalTelemetrySample[]
    PR-->>PC: samples
    PC->>PR: isStale(samples, threshold)
    PR-->>PC: boolean
```
