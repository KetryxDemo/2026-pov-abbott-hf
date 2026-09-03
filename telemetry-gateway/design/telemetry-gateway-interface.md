---
itemId: ifspec-dtg-1-ifspec-dtg-2
itemType: Software Item Spec
itemTitle: System Controller Telemetry Interface - Interface Specs
Software item type: Interface
itemFulfills: KXITM04ZCMKWW14856B8J032ME8A31F, KXITM4YDNF4VQ9A9N5BKR8JKB2V8FFT
---

# System Controller Telemetry Interface

## Purpose

The System Controller Telemetry Interface is the single shared interface
crossing the classification boundary of the system. It lives in the
HeartMate Touch System project rather than in any one subsystem, because
it is the crossing point and is not owned by one subsystem: the System
Controller is the sole producer on both of its channels, the Comms Layer
is the sole consumer-side implementation, the HeartMate Touch App
consumes the full-fidelity Clinical Channel, and the Utility Tool (NPS)
consumes only the filtered Non-Clinical Channel, referred to in the tool
as the service channel.

This design doc covers both interface specs (IFSPEC-DTG-1: Clinical
Channel, IFSPEC-DTG-2: Non-Clinical Channel) together, since they share
a single wire-format definition in `api-spec.yaml` and a single design
rationale: how the boundary between them is defined and enforced, and
how session and staleness metadata is carried alongside the data.

## Design description

The interface is modeled as two logically and schematically separate
channels rather than one channel with optional fields. The Clinical
Channel (IFSPEC-DTG-1) carries Speed in rpm, Power in watts, estimated
Flow in LPM, Pulsatility Index and alarm events - full clinical
fidelity, matching SYS-3's rolling Event and Periodic Log requirement.
The Non-Clinical Channel (IFSPEC-DTG-2) carries only a coarse session
flag (Nominal / Attention / Failed), retrieval job progress and a
connectivity heartbeat - matching SYS-4's plain-language, non-clinical
status requirement and acting as the enforcement point for SWR-PCA-5 (no
clinical data surfaced) on the Utility Tool (NPS) side.

The session model is common to both channels. A channel carries no
payload until the Comms Layer has established and paired a session, and
every sample on either channel carries the timestamp at which it was
received together with the session identifier it arrived on. That
staleness metadata contract is what lets a consumer distinguish "no new
data" from "the same data again", and it is what the data-age badge in
the HeartMate Touch App and the retrieval status in the Utility Tool are
both built on.

Each schema in `api-spec.yaml` carries an explicit
`classificationBoundaryNote` field, so that the boundary intent is
visible directly in the interface contract and in generated reports and
RTM views, not only in prose documentation. The two schemas are
structurally incompatible with each other by design - there is no cast
or projection from the Non-Clinical schema back to anything resembling
clinical data, because the fields simply do not exist on that side. This
is what lets SYS-8 (isolated non-product update pathway) hold under
change: because the Utility Tool's only data source is a schema that
never carries clinical fields, a change to a clinical-side requirement
has no path to reach the Utility Tool through this interface, regardless
of what changes on the producer side.

## Interfaces

- Producer (both channels): System Controller.
- Consumer-side implementation (both channels): Comms Layer, Telemetry
  Stream Unit (`telemetry_stream.c`), implementing SWR-PCF-4 (clinical)
  and SWR-PCF-5 (non-clinical).
- Consumer (Clinical Channel): HeartMate Touch App, Pump Data Retrieval
  Unit (`telemetryClient.ts`), implementing SWR-CP-1.
- Consumer (Non-Clinical Channel): Utility Tool (NPS), shared service
  channel client (`serviceChannelClient.ts`), implementing SWR-PCA-1 and
  SWR-PCA-3.

## Diagram

```mermaid
flowchart TB
    subgraph SC[System Controller - producer]
        FR[Telemetry frames]
    end

    subgraph GW[System Controller Telemetry Interface]
        CC["Clinical Channel (IFSPEC-DTG-1)<br/>speed rpm, power W, estimated flow LPM,<br/>pulsatility index, alarm events"]
        NC["Non-Clinical Channel (IFSPEC-DTG-2)<br/>session flag, job progress,<br/>connectivity heartbeat only"]
    end

    subgraph CL[Comms Layer - consumer-side implementation]
        TS[Telemetry Stream Unit]
    end

    subgraph CP[HeartMate Touch App - product software]
        PR[Pump Data Retrieval Unit]
    end

    subgraph PCA[Utility Tool NPS - non-product software]
        NTC[Service Channel Client]
    end

    FR --> TS
    TS -->|SWR-PCF-4| CC
    TS -->|SWR-PCF-5| NC
    CC -->|SWR-CP-1| PR
    NC -->|SWR-PCA-1, SWR-PCA-3| NTC

    CC -. classification boundary .- NC
```
