---
itemId: unit-cp-27
itemType: Software Item Spec
itemTitle: Clinician Annotation Panel Unit
Software item type: Function
itemFulfills: KXITM0FT9F57RE19ZQS14WTTQ8XTPB3
---

# Clinician Annotation Panel Unit

## Purpose

The Clinician Annotation Panel Unit lets a clinician attach a follow-up
note to a point in time on the periodic log trend, and presents those
notes back on subsequent review (SWR-CP-6). It is the component the
History screen header's Annotate action opens, and the component the
Performance Data Export Unit reads annotations from.

## Design description

An annotation is anchored to a timestamp, not to a chart pixel or a
sample index. The panel resolves the clinician's selection on the trend
to the nearest sample timestamp within the selected periodic log window
and stores that timestamp as the anchor. Anchoring to a sample index
would break as soon as the window selector changed or client-side
downsampling dropped the point, and the note would then render against
the wrong moment in the patient's history.

The panel exposes `createAnnotation()`, `updateAnnotation()` and
`fetchAnnotations(patientId, range, page)`. Notes are written to the
annotation store as append-only revisions: an edit writes a new revision
carrying the editing clinician and timestamp rather than overwriting the
previous text, so a note that informed a clinical decision stays
recoverable after it is reworded. The panel renders the latest revision
and marks a note as edited when more than one revision exists.

Every saved note calls `appendAuditLogEntry()` on the Pump Data Access
Audit Log Unit. A note is both a content write and a pump data access
event, because composing it requires the clinician to have viewed the
underlying log window.

Where a note quotes a telemetry value, the panel renders it through the
`MeasuredValue` wrapper supplied by the Periodic Log Unit Annotation
Unit rather than interpolating a bare number into the note text. The
unit-suffix rule stated in the History Screen GUI Spec applies inside
the annotation panel exactly as it does on the chart and in exports.

On the trend itself, each anchored note is drawn as a marker on the time
axis. Selecting a marker opens the panel at that note; the marker never
replaces or obscures a shaded low flow band, which is a safety flag
rather than a clinician comment and takes visual precedence.

From version 1.1 the same panel is mounted on the Clinical screen
alongside the data-age badge, reading the same annotation store and the
same patient and window context as the History screen (CLP-126). There
is no second store and no Clinical-screen-only note type: a note added
on one screen is visible on the other on next load. The Clinical screen
mount is read-and-append only, with editing of an existing note left on
the History screen where the full window and its surrounding samples are
in view.

## Interfaces

- Consumes: selected timestamp and window context from the History
  screen (IFACE-CP-1) and the Clinical screen.
- Consumes: `MeasuredValue` instances from the Periodic Log Unit
  Annotation Unit for any quoted telemetry value.
- Produces: annotation revisions in the annotation store, read back by
  `fetchAnnotations` for rendering and for the Performance Data Export
  Unit.
- Produces: an `appendAuditLogEntry()` call per saved note.

## Diagram

```mermaid
flowchart TD
    SEL[Clinician selects a point on the trend] --> ANC[Resolve to nearest sample timestamp]
    ANC --> P[Annotation panel opens at anchor]
    P --> NEW[createAnnotation]
    P --> ED[updateAnnotation writes new revision]
    NEW --> ST[Annotation store]
    ED --> ST
    ST --> AUD[appendAuditLogEntry]
    ST --> FET[fetchAnnotations patientId, range, page]
    FET --> MK[Markers on History screen trend]
    FET --> CS[Clinical screen panel - read and append]
    FET --> EXP[Performance Data Export Unit]
```

