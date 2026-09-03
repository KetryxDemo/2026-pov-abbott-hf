---
itemId: unit-cp-7
itemType: Software Item Spec
itemTitle: Step-Up Authentication Unit
Software item type: Security
itemFulfills: KXITM5NVJWH0C3A88T8QCD2RYP1PN62
---

# Step-Up Authentication Unit

## Purpose

The Step-Up Authentication Unit forces a clinician to re-authenticate
immediately before a system parameter change is submitted to the System
Controller from the Settings screen, for example a pump speed or low
speed limit change. It is the control that prevents an unattended or
restored session from being used to alter therapy.

## Design description

The unit exposes a guard, `requireStepUp()`, which the parameter-change
flow must call before submission. The guard evaluates whether a fresh
authentication has occurred within the step-up window; if not, it
raises a re-authentication prompt and blocks submission until the
prompt is satisfied.

The guard is evaluated at the point of submission, not at the point the
Settings screen is opened - a parameter form left open past the window
must still prompt. Equally, restoring a backgrounded tablet session must
re-evaluate the guard rather than re-hydrating the previous
authentication context, since a restored session carries no evidence
that the same clinician is present.

A satisfied prompt authorises exactly one system parameter change. The
unit does not issue a reusable elevated session, and it makes no
judgement about the value being submitted - range checking for speed,
low speed limit and hematocrit belongs to the Settings screen and to the
System Controller.

## Interfaces

- Consumes: submission attempts from the Settings screen parameter change flow.
- Consumes: authentication state from the application identity provider.
- Produces: an allow or block decision, and a re-authentication prompt.

## Diagram

```mermaid
flowchart LR
    submit["System parameter change<br/>submitted"] --> guard{"Fresh auth within<br/>step-up window?"}
    restore["Session restored<br/>from background"] --> guard
    guard -- "yes" --> allow["Allow this one<br/>parameter change"]
    guard -- "no" --> challenge["Raise re-authentication<br/>prompt"]
    challenge --> guard
```
