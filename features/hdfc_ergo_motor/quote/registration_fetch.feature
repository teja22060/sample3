@hdfc_ergo @motor @selenium @smoke @slow
Feature: Quote by registration number
  Fetch vehicle details from registration number KA42M4897 with explicit waits.

  Background:
    Given the HDFC ERGO motor portal is available
    And I am on the HDFC ERGO motor home page with no active quote session

  @TC-HE-REG-001
  Scenario: Registration fetch waits for loader then shows plan or vehicle correction
    When I enter "KA42M4897" in the HDFC ERGO vehicle registration field
    And I click the HDFC ERGO "Get Quote" button
    Then I should see the HDFC ERGO loader text "Fetching your vehicle details"
    And I wait up to 120 seconds until the HDFC ERGO loader is not visible
    And the browser URL should match HDFC ERGO quote path "(register-vehicle|plan-details)"

  @TC-HE-REG-002
  Scenario: Re-submit registration does not leave loader visible beyond timeout
    When I enter "KA42M4897" in the HDFC ERGO vehicle registration field
    And I click the HDFC ERGO "Get Quote" button
    And I wait up to 120 seconds until the HDFC ERGO loader is not visible
    And I navigate back to the HDFC ERGO motor home page
    When I enter "KA42M4897" in the HDFC ERGO vehicle registration field
    And I click the HDFC ERGO "Get Quote" button
    And I wait up to 120 seconds until the HDFC ERGO loader is not visible
    And I should not see the HDFC ERGO loader text "Fetching your vehicle details"