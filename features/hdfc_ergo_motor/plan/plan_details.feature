@hdfc_ergo @motor @selenium @regression
Feature: Plan details
  Comprehensive plan, IDV, NCB, and footer premium on plan-details page (~10% progress).

  Background:
    Given the HDFC ERGO motor portal is available
    And I have an HDFC ERGO motor quote at plan-details for vehicle:
      | make   | model           | year | city              |
      | Nissan | MICRA ACTIVE XL | 2013 | Bengaluru (KA-04) |

  @TC-HE-PLAN-001
  Scenario: Plan details shows vehicle and plan summary
    Then I should see the HDFC ERGO heading "Plan Details"
    And the HDFC ERGO vehicle summary should show make "Nissan"
    And the HDFC ERGO vehicle summary should show model containing "MICRA"
    And the HDFC ERGO vehicle summary should show registration year "2013"
    And the HDFC ERGO plan type should be "Comprehensive"
    And the HDFC ERGO plan tenure should be "1 Year"
    And the HDFC ERGO journey progress should show "10"

  @TC-HE-PLAN-002
  Scenario: IDV is displayed for the vehicle
    Then the HDFC ERGO IDV amount should be displayed in rupees
    And the HDFC ERGO IDV amount should be greater than 0

  @TC-HE-PLAN-003
  Scenario: Footer shows total premium inclusive of GST
    Then the HDFC ERGO footer premium should show label "Incl. GST"
    And the HDFC ERGO footer premium amount should be displayed in rupees
    And I should see the HDFC ERGO link "Premium Breakup"

  @TC-HE-PLAN-004
  Scenario: Personal Accident Cover toggle is available
    Then I should see the HDFC ERGO toggle "Do you want to add Personal Accident Cover?"

  @TC-HE-PLAN-005
  Scenario: Previous claim toggle affects NCB eligibility
    When I set HDFC ERGO toggle "Did you take claim in previous policy?" to "off"
    And I select "0%" in the HDFC ERGO "Select no claim bonus of your last year policy" field
    Then the HDFC ERGO footer premium amount should be displayed in rupees
    When I set HDFC ERGO toggle "Did you take claim in previous policy?" to "on"
    And I wait until HDFC ERGO premium is recalculated
    Then the HDFC ERGO NCB selection should be "0%" or hidden

  @TC-HE-PLAN-006
  Scenario: Proceed navigates to add-ons
    When I click the HDFC ERGO "Proceed" button
    Then the browser URL should contain "/add-ons"
    And I should see the HDFC ERGO heading "Add Ons and Additional Covers"
    And the HDFC ERGO journey progress should show "25"