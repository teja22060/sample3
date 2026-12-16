@razorpay @onboarding @selenium @regression
Feature: Merchant profiling — business PAN and entity type gate
  Path: easy.razorpay.com/merchant/profiling/onboarding

  Background:
    Given Razorpay easy onboarding is available
    And Razorpay onboarding test data is loaded from "features/razorpay_onboarding/mock_data"
    And I completed Razorpay auth for mock user "user_alpha" with country "India"

  @TC-RZ-PROF-001 @smoke
  Scenario: Valid business PAN leads to linked entity type selection
    Given mock entity "private_limited" is selected for profiling
    When I enter business PAN from mock entity "private_limited" on profiling
    And I click "Continue" on Razorpay profiling
    And I wait up to 30 seconds until Razorpay profiling PAN validation finishes
    Then I should see heading "Select your business type"
    And I should see text containing "Linked to PAN"
    And profiling should list subtype choices from mock entity "private_limited"

  @TC-RZ-PROF-002
  Scenario Outline: Profiling shows entity choices per mock PAN type
    Given mock entity "<entity_key>" is selected for profiling
    When I enter business PAN from mock entity "<entity_key>" on profiling
    And I click "Continue" on Razorpay profiling
    Then profiling subtype "<subtype>" should be available for selection

    Examples:
      | entity_key        | subtype            |
      | private_limited   | Private Limited    |
      | llp               | LLP                |
      | proprietorship    | Proprietorship     |
      | partnership       | Partnership        |
      | section_8_company | Section 8 Company  |
      | trust             | Trust              |
      | society           | Society            |
      | huf               | HUF                |
      | public_limited    | Public Limited     |

  @TC-RZ-PROF-003
  Scenario: Start onboarding after choosing profiling subtype
    Given mock entity "private_limited" is selected for profiling
    And I entered business PAN from mock entity "private_limited" on profiling
    When I select profiling subtype "Private Limited" from mock entity "private_limited"
    And I click "Start Onboarding"
    Then the browser URL should contain "easy.razorpay.com/onboarding"
    And I should see Razorpay onboarding milestone sidebar

  @TC-RZ-PROF-004
  Scenario: Invalid PAN format is rejected at profiling
    When I enter "INVALID-PAN" in the Razorpay profiling PAN field
    And I click "Continue" on Razorpay profiling
    Then Razorpay profiling should show a PAN validation error
    And the browser URL should contain "merchant/profiling"

  @TC-RZ-PROF-005
  Scenario: Profiling tip explains personal vs business PAN
    When I am on Razorpay merchant profiling PAN step
    Then I should see text containing "personal PAN"

  @TC-RZ-PROF-006
  Scenario: Back navigation from profiling preserves entered PAN when allowed
    Given mock entity "llp" is selected for profiling
    When I enter business PAN from mock entity "llp" on profiling
    And I click "Continue" on Razorpay profiling
    And I click "Back" on Razorpay profiling
    Then the Razorpay profiling PAN field should contain PAN from mock entity "llp"