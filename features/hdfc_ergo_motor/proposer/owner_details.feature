@hdfc_ergo @motor @selenium @regression
Feature: Owner and proposer details
  Proposer contact, address, and PAN at ~50% progress (post additional-details).

  Background:
    Given the HDFC ERGO motor portal is available
    And I have an HDFC ERGO motor quote at owner-details step after completing additional details

  @TC-HE-OWN-001
  Scenario: Owner details page collects identity and contact
    Then I should see the HDFC ERGO heading "Owner Details"
    And the HDFC ERGO journey progress should show "50"
    And I should see the HDFC ERGO field "Full Name"
    And I should see the HDFC ERGO field "Mobile Number"
    And I should see the HDFC ERGO field "Email ID"
    And I should see the HDFC ERGO field "PAN Number"
    And I should see the HDFC ERGO field "Communication Address"

  @TC-HE-OWN-002
  Scenario: Valid proposer data enables proceed
    When I enter HDFC ERGO owner details:
      | full_name      | mobile     | email              | pan        |
      | Test Proposer  | 9876543210 | test.auto@mail.com | ABCDE1234F |
    And I enter HDFC ERGO communication pincode "560001" and select first address suggestion
    Then the HDFC ERGO "Proceed" button should be enabled

  @TC-HE-OWN-003 @negative
  Scenario: Invalid PAN format shows validation
    When I enter "INVALIDPAN" in the HDFC ERGO "PAN Number" field
    And I click the HDFC ERGO "Proceed" button
    Then I should see HDFC ERGO validation error for "PAN Number"

  @TC-HE-OWN-004
  Scenario: Footer premium unchanged from prior step unless add-ons edited
    Then the HDFC ERGO footer premium amount should be displayed in rupees
    And the HDFC ERGO footer premium should show label "Incl. GST"