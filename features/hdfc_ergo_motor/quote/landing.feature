@hdfc_ergo @motor @selenium @smoke @regression
Feature: Motor quote landing
  User starts private car insurance at motor.hdfcergo.com with registration number or manual path.

  Background:
    Given the HDFC ERGO motor portal is available
    And I am on the HDFC ERGO motor home page with no active quote session

  @TC-HE-MOT-001
  Scenario: Landing page shows registration entry and brand
    Then I should see the HDFC ERGO motor headline containing "Comprehensive Car Insurance"
    And I should see the HDFC ERGO field "Enter Vehicle Registration Number"
    And the HDFC ERGO "Get Quote" button should be disabled
    And I should see the HDFC ERGO link "Proceed without car number"

  @TC-HE-MOT-002
  Scenario: Get Quote enables after valid registration format entered
    When I enter "KA42M4897" in the HDFC ERGO vehicle registration field
    Then the HDFC ERGO "Get Quote" button should be enabled

  @TC-HE-MOT-003
  Scenario: Invalid registration format keeps Get Quote disabled
    When I enter "KA-INVALID" in the HDFC ERGO vehicle registration field
    Then the HDFC ERGO "Get Quote" button should be disabled

  @TC-HE-MOT-004 @slow
  Scenario: Get Quote by registration shows vehicle fetch loader then continues
    When I enter "KA42M4897" in the HDFC ERGO vehicle registration field
    And I click the HDFC ERGO "Get Quote" button
    Then I should see the HDFC ERGO loader text "Fetching your vehicle details"
    And I wait until the HDFC ERGO loader is not visible
    And the browser URL should match HDFC ERGO quote path "(register-vehicle|plan-details)"

  @TC-HE-MOT-005
  Scenario: Proceed without car number opens manual vehicle form
    When I click the HDFC ERGO link "Proceed without car number"
    Then the browser URL should contain "/register-vehicle"
    And I should see the HDFC ERGO heading "Find your vehicle"
    And I should see the HDFC ERGO field label "Car Make"
    And I should see the HDFC ERGO field label "Car Model"
    And I should see the HDFC ERGO field label "Registration Year"
    And I should see the HDFC ERGO field label "Registration City"