---
itemId: unit-pcf-4
itemType: Software Item Spec
itemTitle: Telemetry Stream Unit
Software item type: Function
itemFulfills: KXITM0VAEF15X6V8JABPZACWSGPPEMF, KXITM4PAPWKWPT39EY808XM4ARKFD7F
---

# Telemetry Stream Unit

## Purpose

The Telemetry Stream Unit is the Comms Layer's consumer-side
implementation of the System Controller telemetry stream. It decodes the
frames the System Controller emits and republishes them to the host
application, and it is the single point in the Comms Layer responsible
for deciding what data crosses each of the interface's two channels. It
is therefore also the enforcement point for the classification boundary
between the product and non-product applications built on this layer.

## Design description

The unit maintains two independent republish paths. The clinical-channel
path decodes Speed (rpm), Power (W), estimated Flow (LPM) and
Pulsatility Index frames into a `clinical_telemetry_sample_t` and
republishes at an illustrative 1 Hz, matching SWR-PCF-4. Each sample
carries the timestamp at which the frame was received, so a consumer can
always tell how old the value in front of it is; the unit never
back-dates or interpolates a sample it did not receive. The
service-channel path carries only session state and retrieval job
metadata - a coarse session flag (Nominal / Attention / Failed), job
progress and reconnect counters - into a
`service_telemetry_sample_t` per SWR-PCF-5.

The two struct shapes are deliberately different rather than one struct
with optional fields: the service struct has no field that could ever
carry speed, power, flow, pulsatility index or alarm data, so the
allow-list boundary is enforced by the type definition itself rather
than by runtime filtering logic that could have a bug.

Message integrity is checked before decode. A frame that fails its
integrity check is dropped and counted rather than republished, and a
dropped frame becomes a gap in the consumer's window rather than a
silently substituted value. Retry of a missing frame is requested
through the session layer on a bounded schedule.

At 1.0, this unit had no detection for its own task starving under high
CPU load - if the republish loop missed its cadence, consumers simply
kept showing the last-known sample with no indication it was stale. This
is FMEA-PCF-4. The 1.0.1 hotfix line (TASK-PCF-2) adds
`telemetry_stream_watchdog_check()`, which compares the current time
against the last successful republish timestamp on each channel and
flags a staleness condition once it exceeds an illustrative 5-second
threshold. The watchdog closes the control gap but does not change what
data is republished on either channel - it only adds a staleness signal.

## Interfaces

- Consumes: telemetry frames from the System Controller, over the
  session owned by the Session Management Unit.
- Produces: clinical-channel samples on the System Controller Telemetry
  Interface - Clinical Channel (consumed by the HeartMate Touch App).
- Produces: service-channel samples on the System Controller Telemetry
  Interface - service channel (consumed by the Utility Tool (NPS)).
- Produces: watchdog staleness flag (1.0.1+), currently Comms Layer
  local; not yet surfaced on either channel.

## Diagram

```mermaid
flowchart LR
    subgraph SC[System Controller]
        FR[Telemetry frames]
    end
    subgraph CL[Comms Layer]
        DEC[Decode + integrity check] --> CP[republish_clinical]
        DEC --> NP[republish_service]
        WD[watchdog_check] -.monitors.-> CP
        WD -.monitors.-> NP
    end
    FR --> DEC
    CP --> GC[Clinical Channel: speed, power, flow, PI]
    NP --> GN[Service channel: session flag, job progress]
    GC --> App[HeartMate Touch App]
    GN --> Tool[Utility Tool NPS]
```
