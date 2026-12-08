---
itemId: unit-cp-2
itemType: Software Item Spec
itemTitle: Periodic Log Chart Rendering Unit
Software item type: Function
itemFulfills: KXITM3JE6QCPV6X82GA0XJRPR9BMAYT, KXITM6QYCMB27XW937A352M5E2CN4M0
---

# Periodic Log Chart Rendering Unit

## Purpose

The Periodic Log Chart Rendering Unit renders the History screen
periodic log chart (IFACE-CP-1): a multi-series view of speed, estimated
flow, power and pulsatility index over the selected window, with
sustained low flow periods visually flagged for clinician review.

## Design description

The unit consumes samples from the Pump Data Retrieval Unit and derives
two things from them for display. First, it flags any period where
estimated flow trends below the low flow limit
(`SUSTAINED_LOW_FLOW_THRESHOLD_LPM`, illustrative 2.5 LPM, SWR-CP-2) by
shading that region of the speed and flow series. This constant is
intentionally held separately from the low flow limit preset on the
System Controller itself, which may be configured at 2.5 LPM or 2.0 LPM
and which is what actually raises the audible low flow alarm. The two
reference the same underlying clinical boundary but live in different
subsystems with no direct trace link between them, so a change to the
controller-side preset is a same-domain ripple candidate worth reviewing
for consistency here, even though nothing forces that review
automatically.

Second, the unit renders estimated flow with its unit suffix displayed
alongside every value (SWR-CP-3), since the value is only meaningful to
a clinician when correctly labeled as LPM. This is the surface where
FMEA-CP-1 materializes if the unit label is ever dropped - a clinician
could misread an unlabeled number as a different scale entirely,
mistaking a normal reading for an outlier or vice versa. The same rule
applies to rpm for speed and W for power; pulsatility index is unitless
and is labeled as PI, plotted on its own axis over the 1 to 10 range in
which it is normally observed.

Client-side downsampling runs before plotting on long windows.
Estimated flow is aggregated inside the downsampling pass in integer
mL/min, so every downsampled flow value is converted back to LPM as the
last step of that pass. The conversion happens before the value is
rendered and before the sustained low flow check is evaluated: the
`SUSTAINED_LOW_FLOW_THRESHOLD_LPM` comparison only ever sees LPM, never
mL/min. The flow axis and series label always read LPM, and no
downsampled flow value may reach the chart, the tooltip or the low flow
check in any other unit. This is what keeps the axis label and the
plotted values from disagreeing on long windows (FMEA-CP-1).

Finally, the unit surfaces the data-age badge computed by the Pump Data
Retrieval Unit's `isStale()` check, addressing FMEA-CP-3 (a stale log
window shown without a freshness indicator).

## Interfaces

- Consumes: `ClinicalTelemetrySample[]` and staleness flag from the
  Pump Data Retrieval Unit.
- Produces: rendered History screen periodic log chart (IFACE-CP-1):
  shaded low flow periods, unit-labeled series, data-age badge.

## Diagram

```mermaid
flowchart TD
    S[ClinicalTelemetrySample array] --> DS[Client-side downsampling]
    DS --> CV[Convert downsampled flow mL/min to LPM]
    CV --> LF{estimated flow < 2.5 LPM?}
    LF -->|yes| SH[Shade period as low flow]
    LF -->|no| NS[No shading]
    CV --> PT[Render speed rpm, flow LPM, power W, PI 1-10 with unit labels]
    ST[isStale check] -->|true| BADGE[Show data-age badge]
    ST -->|false| NB[No badge]
```
