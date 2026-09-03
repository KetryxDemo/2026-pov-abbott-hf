Feature: Non-clinical device status
  The Utility Tool presents System Controller state to a service or training user in
  plain language, drawn only from the approved non-clinical vocabulary and the
  non-clinical channel. It carries no clinical decision surface.

  @tests:HPD-10
  Scenario Outline: Battery level maps to approved plain-language status
    Given the System Controller reports a battery level of <percent> percent
    When the Utility Tool renders the device status
    Then the status shown is "<status>"
    And the status text comes from the approved non-clinical vocabulary
    And no clinical field is present on the non-clinical channel

    Examples:
      | percent | status      |
      | 85      | Good        |
      | 40      | Getting low |
      | 12      | Charge now  |
