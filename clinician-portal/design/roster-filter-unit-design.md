---
itemId: unit-cp-6
itemType: Software Item Spec
itemTitle: Patient List Filter Unit
Software item type: Function
itemFulfills: KXITM7W69TP43KM8ZKBJHP8BPY8JHYC
---

# Patient List Filter Unit

## Purpose

The Patient List Filter Unit narrows the multi-patient list to the
subset a clinician wants to act on. It is presentation-side filtering
only; it never changes which patients a clinician is authorised to see,
and it never changes what data is retrieved from a System Controller.

## Design description

The unit exposes `applyPatientListFilter()`, taking the authorised
patient list and a filter specification. The specification supports
filtering by assigned clinician and by System Controller connection
status. Grouping by care team is explicitly not supported - it was
considered during design and descoped before baseline, and the approved
requirement covers assigned clinician only.

Filtering is applied to the already-authorised list returned by the
application's access layer. The unit cannot widen a list: a filter that
matches nothing returns an empty list rather than falling back to the
unfiltered set, so a filtering bug can never expose a patient a
clinician is not entitled to see.

Filter state is held per session so it survives navigation between the
Clinical, Settings, Alarms and History screens, and is cleared on
sign-out.

## Interfaces

- Consumes: the authorised patient list from the application access layer.
- Consumes: a filter specification from the patient list toolbar.
- Produces: the filtered list consumed by the patient list component.

## Diagram

```mermaid
flowchart LR
    access["Application access layer<br/>(authorised patient list)"] --> unit["Patient List<br/>Filter Unit"]
    toolbar["Patient list toolbar<br/>(filter spec)"] --> unit
    unit --> list["Patient list<br/>component"]
    unit -- "no matches" --> empty["Empty list<br/>never the full list"]
```
