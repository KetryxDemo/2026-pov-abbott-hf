---
itemId: unit-cp-29
itemType: Software Item Spec
itemTitle: Periodic Log Window Configuration Unit
Software item type: Function
itemFulfills: KXITM463KH17MVW96SR88RTMV85QYSD
---

# Periodic Log Window Configuration Unit

## Purpose

The Periodic Log Window Configuration Unit lets the clinician choose how much
periodic log history the History screen shows, so a trend can be reviewed
over the window that suits the clinical question.

## Design description

The unit offers the approved set of windows and applies the selection to the
periodic log retrieval request and the trend chart together, so the chart
never shows a window the data was not retrieved for.

The last selection is kept for the session. A window longer than the data
available on the System Controller is accepted, and the chart states the
actual range covered rather than implying data that does not exist.

## Interfaces

- Consumes: clinician window selection; periodic log retrieval results.
- Produces: retrieval window parameters; chart range for the trend chart.
