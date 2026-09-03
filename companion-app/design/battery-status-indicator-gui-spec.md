---
itemId: gui-pca-1
itemType: Software Item Spec
itemTitle: Log Retrieval Status Indicator GUI Spec
Software item type: Interface
itemFulfills: KXITM3XVHX0BDR996TT6DW1TQW9WWH6, KXITM7MAS4TDBB79ZKA27G6V4R6JCM4
---

# Log Retrieval Status Indicator GUI Spec

## Component

The retrieval status indicator in the Utility Tool (NPS). It
communicates the state of an Event and Periodic Log pull from the System
Controller to the service engineer running the tool. The Utility Tool is
non-product software used by engineering and service; it is not a
clinical decision surface.

## Layout

```mermaid
flowchart TB
    subgraph CARD[Retrieval status card]
        ICON[State icon]
        TEXT[Plain-language status text]
        ACTION[Suggested next step]
    end
    CARD --> STATES[Idle / Retrieving / Complete / Failed]
```

## Behavior

| Element | Required behavior | Satisfies |
| --- | --- | --- |
| Status text | Drawn only from the approved plain-language vocabulary: Idle, Retrieving, Complete, Failed. No clinical parameter values, no inferred device condition, no predictions. | Plain-language retrieval status indicator |
| State icon | Matches the status text. Icon and text can never disagree. | Plain-language retrieval status indicator |
| Suggested next step | Tells the engineer what to do next with the retrieval job, not what the System Controller is doing internally. | Plain-language retrieval status indicator |
| Classification boundary | The card renders from the Comms Layer service channel only. No clinical field may be read by this component. | No clinical data surfaced (classification-boundary control) |

## Notes

This component sits on the non-product side of the classification
boundary. The vocabulary constraint is what keeps it there: a status
line that characterised the device's condition rather than the retrieval
job's condition would read as clinical guidance and pull the component
back across the line.
