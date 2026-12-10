---
itemId: gui-cp-1
itemType: Software Item Spec
itemTitle: History Screen GUI Spec
Software item type: Interface
itemFulfills: KXITM4BDXAA3SJZ8C0A1SDZA0R8FNN0, KXITM3JE6QCPV6X82GA0XJRPR9BMAYT, KXITM6QYCMB27XW937A352M5E2CN4M0
---

# History Screen GUI Spec

## Component

History screen (IFACE-CP-1). The clinician-facing screen of the
HeartMate Touch App that presents the Event and Periodic Logs read from
the System Controller, with an illustrative 90-day periodic log window.
This spec defines what the screen must show and how each element
behaves. It does not define pixel geometry, typography, or color - those
live in the design system and are deliberately out of scope here.

## Layout

```mermaid
flowchart TB
    subgraph HEADER[Header bar]
        PT[Patient identifier]
        AGE[Data-age badge]
        ACT[Export and Annotate actions]
    end
    subgraph CHART[Periodic log region]
        SF[Speed and estimated flow series]
        SHADE[Shaded bands marking sustained low flow]
    end
    subgraph SECOND[Secondary series region]
        PIP[Power and Pulsatility Index series]
        UNIT[Unit suffix rendered on every value]
    end
    subgraph EVENTS[Event log region]
        EV[Event log list with window selector]
    end
    HEADER --> CHART --> SECOND --> EVENTS
```

## Reference

![History screen wireframe](patient-trend-dashboard-wireframe.png)

The wireframe defines what the screen must show and how elements relate.
It is not a pixel-accurate mock; layout, typography and color live in the
design system.

## Behavior

| Element | Required behavior | Satisfies |
| --- | --- | --- |
| Periodic log region | Displays the selected periodic log window (illustrative default 90 days) of speed and estimated flow read from the System Controller. Intervals with no data render as gaps, never as interpolated lines. | Display 90-day periodic log window |
| Low-flow shading | Any period where estimated flow trends below the low flow limit is shaded and labeled. Shading is a visual flag for review, not an alarm; the low flow alarm itself is raised by the System Controller. | Flag sustained low flow trend |
| Secondary series | Every displayed value carries its unit suffix: rpm for speed, LPM for estimated flow, W for power. Pulsatility Index is unitless and is labeled as PI. A value may never render bare, including in tooltips, exports, and the annotation panel. | Display estimated flow with correct units |
| Log window selector | Selects the periodic log window presented in the chart and the matching event log range. | Display 90-day periodic log window |
| Data-age badge | Shows the age of the newest sample. Switches to a stale treatment once data exceeds the freshness window. | Display 90-day periodic log window |

## Notes

The unit-suffix rule is the surface where FMEA-CP-1 materializes. An
unlabeled estimated flow value can be misread as a different scale
entirely, so the requirement is stated here as an absolute rather than a
default.

Estimated flow is an estimate derived by the System Controller from
speed, power and the patient's hematocrit. It is presented as such and
is never framed as a measured value.

Rendering logic for this screen lives in the Periodic Log Chart
Rendering Unit (unit-cp-2). This spec governs what a clinician sees;
that unit governs how it is drawn.

