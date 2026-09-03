---
itemId: unit-pcf-1
itemType: Software Item Spec
itemTitle: Session Management Unit
Software item type: Function
itemFulfills: KXITM0AWQNJJZR48H484C8GEF1CA3K2
---

# Session Management Unit

## Purpose

The Session Management Unit owns connection establishment, pairing and
the keepalive loop for a session between the HeartMate Touch tablet
application and the System Controller. It declares the session lost when
keepalives stop arriving and drives the reconnection attempt. It is the
innermost loop in the Comms Layer and the only unit permitted to open,
close or re-establish a session.

## Design description

The unit implements a keepalive loop running at an illustrative 100 Hz
tick. Session setup is a two-step sequence: the tablet application
requests a connection to a named System Controller, and the pairing
exchange must complete before any application traffic is carried. Until
pairing completes the session is held in an unauthenticated state and
carries no clinical data.

Once paired, each tick checks the elapsed time since the last keepalive
acknowledgement against the keepalive timeout. Timing is tuned so that
link loss is declared within the keepalive timeout across the RF load
range, consistent with SWR-PCF-1. When the timeout is exceeded the unit
declares the session lost, notifies the host application, and begins a
bounded reconnection attempt. It never presents a lost session as an
idle one.

Setpoint messages for a system parameter change are only accepted
through `session_submit_setpoint()`, which requires a
`clinician_auth_token_present` flag on an authenticated, paired session.
This is a deliberate coupling point with SWR-PCF-6 (reject setpoint
message on an unauthenticated session): the Comms Layer refuses to
forward a setpoint to the System Controller unless the caller has
already validated a clinician auth token upstream, and it logs the
rejected attempt. A rejected message is never retried on the
application's behalf.

Link metrics are exposed read-only via `session_get_link_metrics()` so
that the Link Quality Estimation Unit can consume frame retry count and
round-trip latency as two of its three input signals, without either
unit needing to share internal state.

## Interfaces

- Consumes: connection and pairing requests from the host application.
- Consumes: keepalive acknowledgements from the System Controller.
- Consumes: setpoint messages, gated on clinician auth token presence
  and an authenticated, paired session (SWR-PCF-6).
- Produces: session state (connecting / paired / lost / reconnecting),
  read by the host application.
- Produces: frame retry count and round-trip latency, read by the Link
  Quality Estimation Unit.

## Diagram

```mermaid
flowchart LR
    A[Setpoint message + auth token] --> B[session_submit_setpoint]
    B -->|authenticated paired session| C[Forward to System Controller]
    B -->|auth missing or unpaired| R[Reject + log attempt]
    K[Keepalive acknowledgement] --> D[session_tick]
    D --> E{Keepalive timeout exceeded?}
    E -->|yes| L[Declare session lost + reconnect]
    E -->|no| H[Session healthy]
    D --> G[session_get_link_metrics]
    G --> Q[Link Quality Estimation Unit]
```
