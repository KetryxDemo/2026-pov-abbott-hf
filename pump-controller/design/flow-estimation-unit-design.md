---
itemId: unit-pcf-2
itemType: Software Item Spec
itemTitle: Link Quality Estimation Unit
Software item type: Function
itemFulfills: KXITM78MKPMRT1J8GPT9Q9QGZGS03MH
---

# Link Quality Estimation Unit

## Purpose

The Link Quality Estimation Unit computes an estimated link quality
score for the wireless session between the tablet application and the
System Controller, since link quality cannot be measured directly. Its
output feeds both the Link Health Alarm Unit (degraded-link detection)
and the Session Management Unit (reconnection decisions).

## Design description

At a 1 Hz update rate, the unit takes the latest radio signal strength
reading, the frame retry count over the preceding interval, and the
measured round-trip latency from the Session Management Unit's keepalive
loop, and applies a linear estimation model to produce a link quality
score in fixed-point units. The model coefficients used in this demo are
illustrative only and are not derived from any bench characterization of
a real radio.

Because a single noisy sample feeding directly into the degraded-link
path could cause spurious notifications, the raw model output is passed
through an exponential smoothing filter before being exposed to callers.
This keeps the estimate responsive enough to catch a genuine sustained
degradation (HAZ-2) within the debounce window, while damping
single-sample dips that are not representative of a sustained condition.

The smoothed estimate is the only value exposed externally
(`link_quality_get_estimate()`); the unit does not expose the raw,
unsmoothed model output, so the notification and telemetry paths stay
consistent with each other.

## Interfaces

- Consumes: radio signal strength - not separately modeled in this repo.
- Consumes: frame retry count and round-trip latency from the Session
  Management Unit.
- Produces: smoothed link quality score, published at 1 Hz to the session
  layer and consumed by the Link Health Alarm Unit.

## Diagram

```mermaid
flowchart LR
    P[Radio signal strength] --> M[Linear estimation model]
    R[Frame retry count] --> M
    S[Round-trip latency] --> M
    M --> F[Exponential smoothing filter]
    F --> E[Smoothed link quality score]
    E --> AL[Link Health Alarm Unit]
    E --> SM[Session Management Unit]
```
