---
itemId: unit-hmt-clinical-charts-gauges
itemType: Software Item Spec
itemTitle: Clinical Charts and Gauges Unit
Software item type: Function
itemFulfills: KXITM6QYCMB27XW937A352M5E2CN4M0
---

# Clinical Charts and Gauges Unit

Modeled on Abbott SDD 91095023 (HMT Flex Charts and Gauges SDD).

## Purpose

Renders the charts and gauges on the Clinical screen:

- **Pump Flow** (LPM): chart and gauge
- **Pump Speed** (RPM): chart and gauge
- **Pump Power** (W): value only
- **Pulsatility Index (PI)**: value only, unitless

Parent design: `clinical-screen-sdd.md` (Clinical Screen SDD).

## Design description

- Consumes `PumpChartState`, updated every second from the
  `PumpControlRepository` stream.
- Every value carries its unit suffix (LPM, RPM, W); PI is labelled `PI`.
  Estimated flow is never shown without `LPM`.
- **Skip rendering:** a missing or invalid sample leaves a gap in the
  chart, never a line dropping to 0.
- **Out-of-range values:** a value outside its predefined bounds is not
  plotted, and the gauge shows `---- RPM` or `-.-`.
- **Axis scaling:** the y-axis maximum scales to the next multiple of
  1000 RPM for speed, so chart scaling stays bounded.
- **Null samples:** a null sample is substituted internally to prevent a
  runtime exception, and is always displayed as a gap or dash, never as 0.

## Interfaces

- Consumes: `PumpChartState`.
- Produces: the rendered chart and gauge widgets for the four panels.
