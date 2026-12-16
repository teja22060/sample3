@razorpay @onboarding @selenium @regression
Feature: KYC — board resolution, power of attorney, and signatory PAN
  Components: board_resolution_or_power_of_attorney_component, signatory_pan_component, signatory_pan_document_component

  Background:
    Given Razorpay onboarding test data is loaded from "features/razorpay_onboarding/mock_data"
    And I completed Razorpay business documents review for mock entity "private_limited"

  @TC-RZ-KYC-001 @smoke
  Scenario: Upload power of attorney for authorised signatory
    Then I should see heading "Upload Board Resolution Or Power of Attorney"
    And I should see signatory name from mock entity "private_limited" in KYC copy
    When I select "Power of Attorney"
    And I upload placeholder file "power_of_attorney" from mock documents
    And I click "Continue" on Razorpay onboarding
    Then I should see signatory PAN entry for mock signatory linked to entity "private_limited"

  @TC-RZ-KYC-002
  Scenario: Upload board resolution instead of POA
    When I select "Board Resolution"
    And I upload placeholder file "board_resolution" from mock documents
    And I click "Continue" on Razorpay onboarding
    Then Razorpay should accept board resolution upload

  @TC-RZ-KYC-003
  Scenario: Board resolution help sample is available
    When I open "What does a Board Resolution look like?"
    Then Razorpay should show board resolution template preview

  @TC-RZ-KYC-004
  Scenario: Enter signatory PAN and upload document
    When I complete board resolution step for mock entity "private_limited" with "Power of Attorney"
    And I enter personal PAN from mock signatory for entity "private_limited"
    And I click "Continue" on Razorpay onboarding
    And I wait up to 90 seconds until Razorpay signatory PAN government validation completes or next step loads
    Then I should see heading "Upload your Signatory PAN"
    When I upload placeholder file "signatory_pan" from mock documents
    And I click "Continue" on Razorpay onboarding
    Then the browser URL should contain "identity_verification"

  @TC-RZ-KYC-005
  Scenario: Proprietorship skips board resolution when not required
    Given I completed Razorpay business documents review for mock entity "proprietorship"
    Then KYC should not require board resolution for mock entity "proprietorship"
    And KYC should treat proprietor as signatory for mock entity "proprietorship"

  @TC-RZ-KYC-006
  Scenario: Invalid signatory PAN format blocked
    When I complete board resolution step for mock entity "private_limited" with "Board Resolution"
    And I enter "BADPAN" in signatory PAN field
    And I click "Continue" on Razorpay onboarding
    Then Razorpay should show signatory PAN validation error