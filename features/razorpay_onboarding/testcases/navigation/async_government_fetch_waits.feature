@razorpay @onboarding @selenium @regression @slow
Feature: Explicit waits for government and CKYC async screens
  Timeouts reference: mock_data/explicit_waits.json
  Aligns with onboarding screenshots (loaders, modals, Fetching details).

  Background:
    Given Razorpay onboarding test data is loaded from "features/razorpay_onboarding/mock_data"

  @TC-RZ-WAIT-001 @smoke
  Scenario: Onboarding hub spinner after Start Onboarding
    Given I completed Razorpay merchant profiling for mock entity "private_limited"
    When I wait up to 90 seconds until Razorpay onboarding hub spinner is not visible
    Then the browser URL should contain "easy.razorpay.com/onboarding"
    And Razorpay onboarding milestone sidebar should be visible

  @TC-RZ-WAIT-002
  Scenario: Business subtype skeleton then options
    Given I reached Razorpay onboarding business details for mock entity "private_limited"
    When I select business registration category "Registered"
    And I click "Continue" on Razorpay onboarding
    Then Razorpay onboarding may show subtype loading skeleton
    And I wait up to 60 seconds until Razorpay business subtype options are visible
    Then I should see business subtype "Private Limited"

  @TC-RZ-WAIT-003
  Scenario: CKYC incorporation — Processing then Fetching modals
    Given I reached Razorpay date of incorporation step for mock entity "private_limited"
    When I enter date of incorporation from mock entity "private_limited"
    And I click "Continue" on Razorpay onboarding
    And I wait up to 120 seconds until Razorpay modal containing "Processing your request" is not visible
    And I wait up to 120 seconds until Razorpay modal containing "Fetching details for a smooth experience" is not visible
    Then within 180 seconds I should see heading "Information fetched from Central KYC"

  @TC-RZ-WAIT-004
  Scenario: Business PAN name government fetch wait or error path
    Given I reached Razorpay business PAN upload for mock entity "private_limited"
    When I upload placeholder file "business_pan" from mock documents
    And I click "Continue" on Razorpay onboarding
    And I enter business PAN from mock entity "private_limited"
    And I click "Continue" on Razorpay onboarding
    And I wait up to 90 seconds until Razorpay business PAN name fetch completes or shows error
    Then I should see heading "Add your Business PAN Name"

  @TC-RZ-WAIT-005
  Scenario: MOA AOA continue triggers GST government fetch loader
    Given I completed Razorpay business details review for mock entity "private_limited"
    When I upload placeholder file "moa" from mock documents
    And I upload placeholder file "aoa" from mock documents
    And I click "Continue" on Razorpay onboarding
    Then Razorpay should show text "Fetching details" within 15 seconds
    And I wait up to 90 seconds until Razorpay text "Fetching details" is not visible
    And I wait up to 60 seconds until Razorpay Continue button on GSTIN step is enabled
    Then I should see heading "Select GSTIN"

  @TC-RZ-WAIT-006
  Scenario: CKYC OTP generate and verify with resend countdown
    Given I reached Razorpay identity verification for mock entity "private_limited"
    When I select "Fetch details with PAN & OTP"
    And I click "Continue" on Razorpay onboarding
    And I enter mobile number from mock signatory for entity "private_limited"
    And I click "Generate OTP"
    And I wait up to 45 seconds until Razorpay OTP input boxes are visible
    Then I should see text matching resend OTP countdown
    When I enter test OTP from mock data for signatory of entity "private_limited"
    And I click "Verify OTP"
    And I wait up to 120 seconds until Razorpay heading "Information fetched from Central KYC" is visible
    Then Aadhaar identity rows from mock CKYC should show status "Verified"

  @TC-RZ-WAIT-007
  Scenario: Registered address sourced from CIN after signatory CKYC
    Given I completed signatory CKYC for mock entity "private_limited"
    When I wait up to 60 seconds until Razorpay heading "Review Registered Business Address" is visible
    Then I should see text containing "sourced and verified from CIN"
    And I should see address from mock entity "private_limited"

  @TC-RZ-WAIT-008
  Scenario: Continue button loading spinner during long backend step
    Given I reached Razorpay date of incorporation step for mock entity "private_limited"
    When I enter date of incorporation from mock entity "private_limited"
    And I click "Continue" on Razorpay onboarding
    Then Razorpay Continue button may show loading spinner
    And I wait up to 180 seconds until Razorpay Continue button loading spinner is not visible on active step