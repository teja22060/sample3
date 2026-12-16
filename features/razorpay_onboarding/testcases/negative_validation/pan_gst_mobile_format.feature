@razorpay @onboarding @selenium @regression @negative
Feature: PAN, GSTIN, mobile, and OTP format validation
  Invalid values: mock_data/invalid_values.json (synthetic only).

  Background:
    Given Razorpay onboarding test data is loaded from "features/razorpay_onboarding/mock_data"

  @TC-RZ-NEG-FMT-001
  Scenario Outline: Profiling PAN rejected for invalid format
    Given I completed Razorpay auth for mock user "user_alpha" with country "India"
    When I enter invalid PAN from mock field "<pan_field>" on Razorpay profiling
    And I click "Continue" on Razorpay profiling
    And I wait up to 30 seconds until Razorpay profiling PAN validation finishes
    Then Razorpay profiling should show a PAN validation error

    Examples:
      | pan_field        |
      | too_short        |
      | too_long         |
      | eleven_chars     |
      | invalid_chars    |
      | lowercase        |
      | spaces           |

  @TC-RZ-NEG-FMT-002
  Scenario: Business PAN text field rejects PAN with extra characters
    Given I reached Razorpay business PAN preview for mock entity "private_limited"
    When I enter invalid PAN from mock field "too_long" on Razorpay onboarding
    And I click "Continue" on Razorpay onboarding
    Then Razorpay should show PAN validation error on business PAN step

  @TC-RZ-NEG-FMT-003
  Scenario: Business PAN text field rejects empty PAN
    Given I reached Razorpay business PAN preview for mock entity "private_limited"
    When I enter invalid PAN from mock field "empty" on Razorpay onboarding
    And I click "Continue" on Razorpay onboarding
    Then Razorpay should show PAN validation error on business PAN step

  @TC-RZ-NEG-FMT-004
  Scenario Outline: Manual GSTIN rejected for invalid format
    Given I completed Razorpay business details review for mock entity "private_limited"
    And I uploaded required business documents for mock entity "private_limited"
    And I clicked "Continue" on Razorpay onboarding
    And I wait up to 90 seconds until Razorpay text "Fetching details" is not visible
    When I choose "Enter a different GSTIN"
    And I enter invalid GSTIN from mock field "<gst_field>"
    And I click "Continue" on Razorpay onboarding
    And I wait up to 60 seconds until Razorpay GSTIN validation finishes
    Then Razorpay should show GSTIN validation error

    Examples:
      | gst_field          |
      | too_short          |
      | too_long           |
      | invalid_format     |
      | wrong_check_digit  |
      | invalid_state_code |
      | empty              |

  @TC-RZ-NEG-FMT-005
  Scenario: Suggested GSTIN list loads after document upload wait
    Given I completed Razorpay business details review for mock entity "private_limited"
    When I upload placeholder file "moa" from mock documents
    And I upload placeholder file "aoa" from mock documents
    And I click "Continue" on Razorpay onboarding
    And I wait up to 90 seconds until Razorpay text "Fetching details" is not visible
    Then within 60 seconds I should see suggested GSTIN from mock entity "private_limited"

  @TC-RZ-NEG-FMT-006
  Scenario Outline: CKYC mobile number rejected before OTP
    Given I reached Razorpay identity verification for mock entity "private_limited"
    When I select "Fetch details with PAN & OTP"
    And I click "Continue" on Razorpay onboarding
    And I enter invalid mobile from mock field "<mobile_field>"
    And I click "Generate OTP"
    Then Razorpay should show mobile number validation error

    Examples:
      | mobile_field |
      | too_short    |
      | too_long     |
      | non_numeric  |
      | wrong_prefix |

  @TC-RZ-NEG-FMT-007
  Scenario Outline: OTP length and character validation
    Given I reached Razorpay CKYC OTP entry for mock entity "private_limited"
    When I enter invalid OTP from mock field "<otp_field>"
    And I click "Verify OTP"
    Then Razorpay should show OTP verification error

    Examples:
      | otp_field   |
      | too_short   |
      | too_long    |
      | non_numeric |
      | empty       |

  @TC-RZ-NEG-FMT-008
  Scenario: Signatory PAN field rejects invalid format
    Given I completed Razorpay business documents review for mock entity "private_limited"
    And I completed board resolution or POA step for mock entity "private_limited"
    When I enter invalid PAN from mock field "invalid_chars" in signatory PAN field
    And I click "Continue" on Razorpay onboarding
    Then Razorpay should show signatory PAN validation error