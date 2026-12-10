Feature: Estimated flow display on the Clinical screen
  Each scenario carries the requirement it verifies (@tests) and the condition
  the System Controller simulator injects over the clinical channel. The
  harness reads what the Clinical screen shows and compares it against the
  requirement, covering normal, boundary and fault conditions.

  @tests:KXITM6QYCMB27XW937A352M5E2CN4M0
  @id:estimated-flow-display-normal
  Scenario: Estimated flow is shown in LPM (normal condition)
    Given the simulator reports estimated flow of 4500 mL/min
    When the clinician opens the Clinical screen
    Then estimated flow is shown as "4.5 LPM"

  @tests:KXITM6QYCMB27XW937A352M5E2CN4M0
  @id:estimated-flow-display-boundary
  Scenario: Estimated flow is shown in LPM at the low-flow limit (boundary condition)
    Given the simulator reports estimated flow of 2500 mL/min
    When the clinician opens the Clinical screen
    Then estimated flow is shown as "2.5 LPM"

  @tests:KXITM6QYCMB27XW937A352M5E2CN4M0
  @id:estimated-flow-display-fault
  Scenario: No estimated flow value is shown when the simulator reports none (fault condition)
    Given the simulator reports estimated flow of none mL/min
    When the clinician opens the Clinical screen
    Then estimated flow is shown as "--"
