---
itemId: unit-cp-26
itemType: Software Item Spec
itemTitle: Periodic Log Unit Annotation Unit
Software item type: Function
itemFulfills: KXITM02RA3J8GH18KDVJK358BRK8QZK
---

# Periodic Log Unit Annotation Unit

## Purpose

The Periodic Log Unit Annotation Unit guarantees that every estimated
flow value leaving the periodic log carries its unit, so a downsampled
point cannot be read at the wrong scale.

## Design description

The unit wraps flow values in a `MeasuredValue` carrying both magnitude
and unit, and the periodic log rendering and export paths accept only
that type. A bare number will not compile against the interface, which
is the point - the failure mode this addresses was a correct value
rendered without its unit after downsampling.

The unit is applied at the boundary where samples enter the periodic log
path, so the chart, the tooltip and the export all read the same wrapped
value. Downsampling operates on the magnitude and carries the unit
through untouched; it never reconstructs a value from a raw number.

No conversion happens here. Values arrive in the units the retrieval
path supplies - rpm, LPM, W and unitless PI - and are labelled, not
rescaled.

## Interfaces

- Consumes: `ClinicalTelemetrySample[]` entering the periodic log path.
- Produces: `MeasuredValue` instances consumed by rendering, tooltip and export.

## Diagram

```mermaid
flowchart LR
    samples["Telemetry samples"] --> wrap["Wrap as MeasuredValue<br/>(magnitude + unit)"]
    wrap --> down["Downsample<br/>(magnitude only)"]
    down --> chart["Chart"]
    down --> tip["Tooltip"]
    down --> exp["Export"]
```
