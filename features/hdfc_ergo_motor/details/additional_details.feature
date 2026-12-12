@hdfc_ergo @motor @selenium @regression @slow
Feature: Additional details (vehicle and previous policy)
  Capture registration, engine, chassis, and prior insurer at ~40% progress with validation loaders.

  Background:
    Given the HDFC ERGO motor portal is available
    And I have an HDFC ERGO motor quote at additional-details step with registration "KA42M4897"

  @TC-HE-DET-001
  Scenario: Additional details form shows required vehicle fields
    Then I should see the HDFC ERGO heading "Additional Details"
    And the HDFC ERGO journey progress should show "40"
    And I should see the HDFC ERGO field "Registration No" with value "KA42M4897"
    And I should see the HDFC ERGO field "Engine No"
    And I should see the HDFC ERGO field "Chassis No"
    And I should see the HDFC ERGO field "Registration Date"
    And I should see the HDFC ERGO section "Previous Policy Details"

  @TC-HE-DET-002 @slow
  Scenario: Registration validation shows loader then accepts valid engine and chassis
    When I enter "23423423" in the HDFC ERGO "Engine No" field
    And I enter "W3T54T64EESGSD" in the HDFC ERGO "Chassis No" field
    And I set HDFC ERGO "Registration Date" to "12/12/2013"
    Then I may see the HDFC ERGO loader text "Validating vehicle..."
    And I wait up to 90 seconds until the HDFC ERGO loader is not visible
    And the HDFC ERGO "Engine No" field should not show validation error

  @TC-HE-DET-003
  Scenario: Previous policy comprehensive requires insurer policy number and end date
    When I select "ACKO GENERAL INSURANCE LIMITED" in the HDFC ERGO "Insurer Name" field
    And I select HDFC ERGO policy type "Comprehensive"
    And I enter "POLTEST123456" in the HDFC ERGO "Policy No" field
    And I set HDFC ERGO "Policy End Date" to "16/10/2025"
    Then the HDFC ERGO "Proceed" button should be enabled

  @TC-HE-DET-004 @slow
  Scenario: Proceed triggers vehicle details validation loader
    When I complete HDFC ERGO additional details with valid test data
    And I click the HDFC ERGO "Proceed" button
    Then I may see the HDFC ERGO loader text "Validating your vehicle details..."
    And I wait up to 90 seconds until the HDFC ERGO loader is not visible
    And the browser URL should contain HDFC ERGO post-details path "(owner-details|nominee-details|review)"

  @TC-HE-DET-005 @negative
  Scenario: Missing mandatory previous policy fields block proceed
    When I clear the HDFC ERGO "Policy No" field
    And I click the HDFC ERGO "Proceed" button
    Then I should see HDFC ERGO required field validation for "Policy No"
    And the browser URL should contain "/other-details"