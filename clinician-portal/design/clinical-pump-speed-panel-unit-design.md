---
itemId: unit-hmt-clinical-speed-panel
itemType: Software Item Spec
itemTitle: Clinical Pump Speed Panel Unit
Software item type: Function
itemFulfills: KXITM6QYCMB27XW937A352M5E2CN4M0, KXITM3N6HJHTTPZ998THAYRZA6Z4BFY
---

# Clinical Pump Speed Panel Unit

## Purpose

Renders the header strip of the Clinical screen's Pump Speed panel:
**Fixed Speed**, **Low Limit (Speed)** and **Hematocrit**, as reported by
the System Controller. Parent design: `clinical-screen-sdd.md` (Clinical
Screen SDD).

## Design description

- **Inputs:**
  - `PumpChartState` from `PumpChartCubit`, carrying Fixed Speed, Low Limit,
    Hematocrit, the Hematocrit last-modified date, and a validity flag per
    value.
  - The active-alarm state from the Alarms unit.
- **Display rules:**
  - A value is shown only when its validity flag is true. Otherwise it
    renders as dashes (`----`).
  - Fixed Speed and Low Limit carry the `RPM` suffix. Hematocrit carries
    `%`, placed according to the active locale's number format. The value is
    formatted with the shared `HematocritFormatter` (the same formatter the
    Home panel uses), so `%` placement is identical on every panel in
    right-to-left locales (ar_EG, he_IL).
  - The Hematocrit last-modified date is shown in the controller's local
    date. The controller stores the date only, with no time.
- **Refresh:** the strip re-evaluates validity on every state emission,
  including the first frame after controller communication is restored.

## Known open anomalies on this unit (91168328 Rev 6)

| Anomaly | Behaviour | Design rule it breaks |
|---|---|---|
| HMTFSW-6822 / FLEX-933 | Hematocrit last-modified date shown in UTC (±1 day) | Local-date display |
| HMTFSW-7541 / FLEX-994 | PI, Fixed Speed, Low Limit and Hematocrit stay as dashes after comms restored while the Communication Fault alarm is active | Refresh on every state emission |

FLEX-933 and FLEX-994 remain deferred (use as is). A change to this unit should
re-verify both.

## Resolved by this change

| Anomaly | Fix |
|---|---|
| HMTFSW-7615 | Hematocrit `%` is now formatted by the shared `HematocritFormatter`, matching the Home panel in Arabic and Hebrew |


## Interfaces

- Consumes: `PumpChartState` (`PumpChartCubit`) and the alarm state.
- Produces: the rendered Pump Speed header strip.
