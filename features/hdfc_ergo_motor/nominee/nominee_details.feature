@hdfc_ergo @motor @selenium @regression
Feature: Nominee details
  Nominee capture when Personal Accident or owner benefit requires beneficiary (~55% progress).

  Background:
    Given the HDFC ERGO motor portal is available
    And I have an HDFC ERGO motor quote at nominee-details step after completing owner details
    And HDFC ERGO Personal Accident Cover is selected on the quote

  @TC-HE-NOM-001
  Scenario: Nominee page shows relationship and share
    Then I should see the HDFC ERGO heading "Nominee Details"
    And the HDFC ERGO journey progress should show "55"
    And I should see the HDFC ERGO field "Nominee Name"
    And I should see the HDFC ERGO field "Relationship"
    And I should see the HDFC ERGO field "Nominee Age"
    And I should see the HDFC ERGO field "Share Percentage"

  @TC-HE-NOM-002
  Scenario: Single nominee at 100 percent share proceeds
    When I enter HDFC ERGO nominee details:
      | name          | relationship | age | share |
      | Nominee Auto  | Spouse       | 30  | 100   |
    And I click the HDFC ERGO "Proceed" button
    Then the browser URL should contain "/review"

  @TC-HE-NOM-003 @negative
  Scenario: Nominee shares must total 100 percent
    When I add HDFC ERGO nominee with share 60 percent
    And I add HDFC ERGO nominee with share 30 percent
    And I click the HDFC ERGO "Proceed" button
    Then I should see HDFC ERGO validation error containing "100"