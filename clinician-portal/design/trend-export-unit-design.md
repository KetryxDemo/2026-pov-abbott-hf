---
itemId: unit-cp-4
itemType: Software Item Spec
itemTitle: Performance Data Export Unit
Software item type: Function
itemFulfills: KXITM6SVKDB0JYY9SSRWTMB6PRCVTSZ
---

# Performance Data Export Unit

## Purpose

The Performance Data Export Unit produces an offline copy of a patient's
Event and Periodic Logs, with any clinician annotations, so performance
data can be reviewed or archived away from the tablet, or attached to a
case note. It is the only component permitted to serialise clinical pump
data out of the application boundary.

## Design description

The unit exposes `exportLogWindow()`, parameterised by patient id and a
date range. It assembles three inputs: the samples supplied by the Pump
Data Retrieval Unit, the clinician annotations held against that window,
and a header block carrying patient identifier, export timestamp and the
exporting clinician.

Annotations are fetched through a paginated query. Each page must be
consumed before serialisation begins - a partial read silently produces
an export that looks complete but is missing annotation rows, which is
the failure mode recorded against this unit during verification.

Export format is CSV for the demo. The header block is emitted as
comment rows so the payload remains machine-readable, and the sample
rows carry the same field set the Pump Data Retrieval Unit returns, in
the units the Periodic Log Chart Rendering Unit displays them - rpm,
LPM, W and unitless PI. No unit conversion happens here.

## Interfaces

- Consumes: `ClinicalTelemetrySample[]` from the Pump Data Retrieval Unit.
- Consumes: annotation records via the paginated annotation query.
- Produces: a CSV export stream returned to the tablet app.

## Diagram

```mermaid
sequenceDiagram
    participant UI as History screen
    participant EX as Performance Data Export Unit
    participant PR as Pump Data Retrieval Unit
    participant AN as Annotation Store
    UI->>EX: exportLogWindow(patientId, range)
    EX->>PR: fetchLogWindow(patientId, range)
    PR-->>EX: samples
    loop until no further pages
        EX->>AN: fetchAnnotations(patientId, range, page)
        AN-->>EX: annotation page
    end
    EX-->>UI: CSV export
```

