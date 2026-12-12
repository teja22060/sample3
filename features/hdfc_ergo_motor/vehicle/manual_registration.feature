@hdfc_ergo @motor @selenium @regression @slow
Feature: Manual vehicle registration (Find your vehicle)
  User selects make, model, year, and RTO city when registration lookup is unavailable or skipped.

  Background:
    Given the HDFC ERGO motor portal is available
    And I am on the HDFC ERGO motor home page with no active quote session
    When I click the HDFC ERGO link "Proceed without car number"
    Then I should see the HDFC ERGO heading "Find your vehicle"

  @TC-HE-VEH-001
  Scenario: Car Make dropdown lists manufacturers
    When I open the HDFC ERGO "Car Make" dropdown
    Then the HDFC ERGO dropdown should include option "Nissan"
    And the HDFC ERGO dropdown should include option "Hyundai"
    And the HDFC ERGO dropdown should include option "Maruti"

  @TC-HE-VEH-002
  Scenario: Model list depends on make selection
    When I select "Nissan" in the HDFC ERGO "Car Make" field
    And I open the HDFC ERGO "Car Model" dropdown
    Then the HDFC ERGO dropdown should include option "MICRA ACTIVE XL"

  @TC-HE-VEH-003
  Scenario: Registration year dropdown shows eligible years
    When I select "Nissan" in the HDFC ERGO "Car Make" field
    And I select "MICRA ACTIVE XL" in the HDFC ERGO "Car Model" field
    And I open the HDFC ERGO "Registration Year" dropdown
    Then the HDFC ERGO dropdown should include option "2013"

  @TC-HE-VEH-004
  Scenario: Registration city search shows Bengaluru RTO codes
    When I select "Nissan" in the HDFC ERGO "Car Make" field
    And I select "MICRA ACTIVE XL" in the HDFC ERGO "Car Model" field
    And I select "2013" in the HDFC ERGO "Registration Year" field
    And I type "benga" in the HDFC ERGO "Registration City" field
    Then the HDFC ERGO city suggestions should include "Bengaluru (KA-04)"

  @TC-HE-VEH-005
  Scenario: Complete manual vehicle and reach plan details
    When I select "Nissan" in the HDFC ERGO "Car Make" field
    And I select "MICRA ACTIVE XL" in the HDFC ERGO "Car Model" field
    And I select "2013" in the HDFC ERGO "Registration Year" field
    And I select city "Bengaluru (KA-04)" from HDFC ERGO registration city suggestions
    And I click the HDFC ERGO "Get Quote" button
    Then I should see the HDFC ERGO loader text "Fetching your vehicle details"
    And I wait until the HDFC ERGO loader is not visible
    Then the browser URL should contain "/plan-details"
    And I should see the HDFC ERGO heading "Plan Details"
    And the HDFC ERGO journey progress should show "10"

  @TC-HE-VEH-006
  Scenario: Get Quote stays disabled until all four vehicle fields are set
    When I select "Nissan" in the HDFC ERGO "Car Make" field
    Then the HDFC ERGO "Get Quote" button should be disabled
    When I select "MICRA ACTIVE XL" in the HDFC ERGO "Car Model" field
    And I select "2013" in the HDFC ERGO "Registration Year" field
    And I select city "Bengaluru (KA-04)" from HDFC ERGO registration city suggestions
    Then the HDFC ERGO "Get Quote" button should be enabled