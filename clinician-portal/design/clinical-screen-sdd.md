---
itemId: sdd-hmt-clinical
itemType: Software Item Spec
itemTitle: Clinical Screen SDD
Software item type: Interface
itemFulfills: KXITM6QYCMB27XW937A352M5E2CN4M0, KXITM3N6HJHTTPZ998THAYRZA6Z4BFY
---

# Clinical Screen SDD

Modeled on Abbott SDD 91095024 (HMT Flex Clinical SDD, Rev 4), moved from
Word into Markdown next to the code it describes.

## Purpose and scope

Documents the software unit that manages and renders the GUI elements of
the Clinical screen in the HeartMate Touch app. The Clinical screen is
reached from the Side Navigation Panel.

## Design overview

- Four panels, one per pump data type:
  - **Pump Flow** and **Pump Speed** show a chart and a gauge.
  - **Pump Power** and **Pulsatility Index (PI)** show the numeric value only.
- The Pump Speed panel also carries a header strip with **Fixed Speed**,
  **Low Limit (Speed)** and **Hematocrit**
  (see `clinical-pump-speed-panel-unit-design.md`).
- A bottom-right section holds two buttons: **Start/Stop Pump** and
  **Implant Checklist** (see `clinical-pump-control-buttons-unit-design.md`).
- Chart and gauge rendering is owned by the Charts and Gauges unit
  (see `clinical-charts-and-gauges-unit-design.md`).

## Child design units

| Unit | Design file |
|---|---|
| Pump Speed panel header (Fixed Speed, Low Limit, Hematocrit) | `clinical-pump-speed-panel-unit-design.md` |
| Charts and gauges (Flow, Speed, Power, PI) | `clinical-charts-and-gauges-unit-design.md` |
| Start/Stop Pump and Implant Checklist buttons | `clinical-pump-control-buttons-unit-design.md` |

## State management

All Clinical screen widgets are stateless. State comes from the BLoC
pattern (`flutter_bloc`):

- `PumpChartCubit` listens to the `PumpControlRepository` stream, which
  updates chart data every second, and emits `PumpChartState`.
- `NavigationCubit`, provided at the root of the widget tree, owns the
  button flows.

## Layout

The layout supports the 36 localized languages: labels are sized with
measured-width planning, and the Power and PI gauges fit double-digit values.

## Safety-related aspects

- Missing or invalid samples render as gaps, never as a drop to 0.
- Values outside predefined bounds are never displayed. An invalid value
  shows as `---- RPM` or `-.-`.
- Chart maximums are constrained to limits; the y-axis scales to the next
  multiple of 1000 RPM.

## Diagram

```mermaid
flowchart TD
    REPO[PumpControlRepository stream, 1 s] --> PCC[PumpChartCubit]
    PCC --> FLOW[Pump Flow panel: chart + gauge]
    PCC --> SPEED[Pump Speed panel: chart + gauge + header strip]
    PCC --> POWER[Pump Power panel: value]
    PCC --> PI[PI panel: value]
    NAV[NavigationCubit] --> BTN[Start/Stop Pump and Implant Checklist buttons]
```
