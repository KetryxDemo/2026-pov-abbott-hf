---
itemId: unit-hmt-clinical-pump-buttons
itemType: Software Item Spec
itemTitle: Clinical Pump Control Buttons Unit
Software item type: Safety
itemFulfills: KXITM5NVJWH0C3A88T8QCD2RYP1PN62
---

# Clinical Pump Control Buttons Unit

Modeled on the button section of Abbott SDD 91095024 and on SDD 91109691
(HMT Flex Pump SDD).

## Purpose

Renders the bottom-right section of the Clinical screen:

- **Start/Stop Pump:** opens the Start Pump or Stop Pump flow.
- **Implant Checklist:** opens the Implant Checklist panel.

Parent design: `clinical-screen-sdd.md` (Clinical Screen SDD).

## Design description

- Each button is wrapped in a `GestureDetector`.
- The Start/Stop button reads `pumpCanStart` from `NavigationModel`, held
  in `NavigationState`. The button's appearance and action follow the pump
  state:

  | Pump state | Label | Icon | Background | Calls |
  |---|---|---|---|---|
  | Not started | START PUMP | play | green | `NavigationCubit.togglePumpStartWorkFlow` |
  | Running | STOP PUMP | stop | grey (screen background) | `NavigationCubit.togglePumpStopWorkFlow` |

- Implant Checklist calls `NavigationCubit.toggleImplantChecklistPanel`.
- **Authentication:** a pump start or stop is a pump parameter change. The
  flow requires clinician re-authentication before the command is sent to
  the System Controller.

## Interfaces

- Consumes: `NavigationState` (`NavigationCubit`, provided at the widget
  tree root).
- Produces: Start Pump, Stop Pump and Implant Checklist flows.
