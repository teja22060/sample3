@razorpay @onboarding @selenium @regression @negative
Feature: Negative validation — cross-step guards
  See also: upload_size_limits.feature, pan_gst_mobile_format.feature

  Background:
    Given Razorpay onboarding test data is loaded from "features/razorpay_onboarding/mock_data"

  @TC-RZ-NEG-001
  Scenario: Profiling PAN with wrong length
    Given I completed Razorpay auth for mock user "user_alpha" with country "India"
    When I enter invalid PAN from mock field "too_short" on Razorpay profiling
    And I click "Continue" on Razorpay profiling
    And I wait up to 30 seconds until Razorpay profiling PAN validation finishes
    Then Razorpay profiling should show a PAN validation error

  @TC-RZ-NEG-002
  Scenario: Business PAN mismatch with selected subtype fourth character
    Given I reached Razorpay business PAN preview for mock entity "private_limited"
    When I enter business PAN from mock entity "proprietorship"
    And I click "Continue" on Razorpay onboarding
    Then Razorpay should show PAN incompatible with subtype error or block continue

  @TC-RZ-NEG-003
  Scenario: GSTIN format validation on manual entry
    Given I completed Razorpay business details review for mock entity "private_limited"
    And I uploaded required business documents for mock entity "private_limited"
    And I clicked "Continue" on Razorpay onboarding
    And I wait up to 90 seconds until Razorpay text "Fetching details" is not visible
    When I choose "Enter a different GSTIN"
    And I enter invalid GSTIN from mock field "invalid_format"
    And I click "Continue" on Razorpay onboarding
    And I wait up to 60 seconds until Razorpay GSTIN validation finishes
    Then Razorpay should show GSTIN validation error

  @TC-RZ-NEG-004
  Scenario: OTP max attempts or lockout message
    Given I reached Razorpay identity verification for mock entity "private_limited"
    When I select "Fetch details with PAN & OTP"
    And I click "Continue" on Razorpay onboarding
    And I enter mobile number from mock signatory for entity "private_limited"
    And I click "Generate OTP"
    And I wait up to 45 seconds until Razorpay OTP input boxes are visible
    And I enter invalid OTP from mock otp data field "invalid_otp" three times
    Then Razorpay should block further OTP attempts or require resend

  @TC-RZ-NEG-005
  Scenario: Bank account number with non-digits
    Given I completed signatory CKYC for mock entity "private_limited"
    And I confirmed registered address for mock entity "private_limited"
    When I enter invalid bank value from mock field "account_non_digits" in "Bank Account number"
    And I enter "SBIN0001234" in "Bank IFSC code"
    And I click "Continue" on Razorpay onboarding
    Then Razorpay should show bank account number validation error

  @TC-RZ-NEG-006
  Scenario: Missing MOA when AOA uploaded for Private Limited
    Given I completed Razorpay business details review for mock entity "private_limited"
    When I upload placeholder file "aoa" from mock documents only
    And I attempt to click "Continue" on Razorpay onboarding
    Then Razorpay should prevent continue until MOA is uploaded

  @TC-RZ-NEG-007
  Scenario: Missing AOA when MOA uploaded for Private Limited
    Given I completed Razorpay business details review for mock entity "private_limited"
    When I upload placeholder file "moa" from mock documents only
    And I attempt to click "Continue" on Razorpay onboarding
    Then Razorpay should prevent continue until AOA is uploaded

  @TC-RZ-NEG-008
  Scenario: Only invalid file type on MOA blocks GST fetch
    Given I completed Razorpay business details review for mock entity "private_limited"
    When I upload placeholder file "invalid_type" from mock documents to "Memorandum of Association"
    Then Razorpay should reject MOA upload with format error
    And Razorpay should not show text "Fetching details"