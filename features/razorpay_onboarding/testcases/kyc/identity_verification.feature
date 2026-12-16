@razorpay @onboarding @selenium @regression
Feature: KYC — identity verification via CKYC OTP and alternatives
  Components: identity_verification_component, authorized_signatory_ckyc_preview_component

  Background:
    Given Razorpay onboarding test data is loaded from "features/razorpay_onboarding/mock_data"
    And I reached Razorpay identity verification for mock entity "private_limited"

  @TC-RZ-KYC-ID-001 @smoke
  Scenario: Fetch signatory details with PAN and OTP
    Then I should see heading "Add identity proof for authorised signatory"
    When I select "Fetch details with PAN & OTP"
    And I click "Continue" on Razorpay onboarding
    Then I should see CKYC mobile prompt for mock signatory of entity "private_limited"
    When I enter mobile number from mock signatory for entity "private_limited"
    And I click "Generate OTP"
    And I wait up to 45 seconds until Razorpay OTP input boxes are visible
    And I enter test OTP from mock data for signatory of entity "private_limited"
    And I click "Verify OTP"
    And I wait up to 120 seconds until Razorpay heading "Information fetched from Central KYC" is visible
    Then I should see heading "Information fetched from Central KYC"
    And Aadhaar identity rows from mock CKYC should show status "Verified"

  @TC-RZ-KYC-ID-002
  Scenario: Wrong OTP rejected with resend countdown
    When I select "Fetch details with PAN & OTP"
    And I click "Continue" on Razorpay onboarding
    And I enter mobile number from mock signatory for entity "private_limited"
    And I click "Generate OTP"
    And I enter invalid OTP from mock otp data field "invalid_otp"
    And I click "Verify OTP"
    Then Razorpay should show OTP verification error
    And I should see text matching resend OTP countdown

  @TC-RZ-KYC-ID-003
  Scenario: Manual document upload path
    When I follow link "Prefer to upload manually? Upload documents instead"
    Then Razorpay manual KYC upload options should be visible
    When I upload placeholder file "signatory_pan" from mock documents as identity proof
    And I click "Continue" on Razorpay onboarding
    Then Razorpay should accept manual identity upload path

  @TC-RZ-KYC-ID-004
  Scenario: DigiLocker Aadhaar path is selectable
    When I select "Share Aadhaar details via DigiLocker"
    Then I should see text containing "linked with Aadhaar"
    When I click "Continue" on Razorpay onboarding
    Then Razorpay DigiLocker flow should start or show integration prompt

  @TC-RZ-KYC-ID-005
  Scenario: CKYC preview view and edit before continue
    When I complete CKYC OTP verification for mock entity "private_limited"
    And I click "View and Edit" on signatory CKYC preview
    Then signatory identity rows should be editable or viewable
    When I click "Continue" on Razorpay onboarding
    Then the browser URL should contain "address" or "bank"