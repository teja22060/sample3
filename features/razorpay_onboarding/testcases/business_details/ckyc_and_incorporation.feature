@razorpay @onboarding @selenium @regression
Feature: Business details — incorporation date and Central KYC fetch
  Components: date_of_incorporation_preview_component, ckyc_details_preview_component

  Background:
    Given Razorpay onboarding test data is loaded from "features/razorpay_onboarding/mock_data"
    And I reached Razorpay date of incorporation step for mock entity "private_limited"

  @TC-RZ-BD-CKYC-001 @smoke
  Scenario: Confirm incorporation date and complete CKYC fetch
    When I enter date of incorporation from mock entity "private_limited"
    And I click "Continue" on Razorpay onboarding
    Then Razorpay should show processing modal from mock CKYC messages
    And I wait up to 120 seconds until Razorpay modal containing "Processing your request" is not visible
    And I wait up to 120 seconds until Razorpay modal containing "Fetching details for a smooth experience" is not visible
    And within 180 seconds I should see heading "Information fetched from Central KYC"
    And Razorpay should display CIN from mock entity "private_limited" with status "Verified"

  @TC-RZ-BD-CKYC-002
  Scenario: Incorporation help tooltip content
    When I open "Where can I find my Date of Incorporation?"
    Then I should see text containing "Certificate of Incorporation"

  @TC-RZ-BD-CKYC-003
  Scenario: CKYC consent text before continue
    When I enter date of incorporation from mock entity "private_limited"
    Then I should see text containing "Central KYC"
    And I should see link "Know More"

  @TC-RZ-BD-CKYC-004
  Scenario: View and edit CKYC fetched details before confirm
    When I complete CKYC fetch for mock entity "private_limited"
    And I click "View and Edit" on CKYC preview
    Then Razorpay CKYC edit form should show CIN from mock entity "private_limited"
    When I save CKYC edits without changes
    And I click "Continue" on Razorpay onboarding
    Then the browser URL should contain "billing_label" or "brand"

  @TC-RZ-BD-CKYC-005
  Scenario Outline: Incorporation step for entity types with mock dates
    Given I reached Razorpay date of incorporation step for mock entity "<entity_key>"
    When I enter date of incorporation from mock entity "<entity_key>"
    And I click "Continue" on Razorpay onboarding
    Then Razorpay CKYC or manual verification path should match mock entity "<entity_key>"

    Examples:
      | entity_key        |
      | public_limited    |
      | section_8_company |
      | llp               |
      | partnership       |
      | trust             |
      | society           |
      | huf               |

  @TC-RZ-BD-CKYC-006
  Scenario: Future incorporation date is rejected
    When I enter date of incorporation "31-12-2099"
    And I click "Continue" on Razorpay onboarding
    Then Razorpay should show incorporation date validation error