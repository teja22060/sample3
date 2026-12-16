@razorpay @onboarding @selenium @regression @negative
Feature: Upload size limits — PAN 5 MiB, MOA/AOA 15 MiB
  Fixtures: mock_data/documents.json placeholder_files (oversize_* keys).
  Limits: business_pan_mb 5, moa_aoa_mb 15, signatory_pan_mb 5.

  Background:
    Given Razorpay onboarding test data is loaded from "features/razorpay_onboarding/mock_data"

  @TC-RZ-NEG-SZ-001
  Scenario: Business PAN PDF over 5 MiB rejected
    Given I reached Razorpay business PAN upload for mock entity "private_limited"
    When I upload placeholder file "oversize_business_pan_pdf_6mb" from mock documents
    Then Razorpay should reject upload exceeding 5 MB for business PAN

  @TC-RZ-NEG-SZ-002
  Scenario: Business PAN JPG over 5 MiB rejected
    Given I reached Razorpay business PAN upload for mock entity "private_limited"
    When I upload placeholder file "oversize_business_pan_jpg_6mb" from mock documents
    Then Razorpay should reject upload exceeding 5 MB for business PAN

  @TC-RZ-NEG-SZ-003
  Scenario: Valid business PAN JPG under 5 MiB accepted
    Given I reached Razorpay business PAN upload for mock entity "private_limited"
    When I upload placeholder file "business_pan_jpg" from mock documents
    Then Razorpay should show upload success for placeholder "business_pan_jpg"

  @TC-RZ-NEG-SZ-004
  Scenario: MOA PDF over 15 MiB rejected
    Given I completed Razorpay business details review for mock entity "private_limited"
    When I upload placeholder file "oversize_moa_16mb" from mock documents to "Memorandum of Association"
    Then Razorpay should reject upload exceeding 15 MB for MOA

  @TC-RZ-NEG-SZ-005
  Scenario: AOA PDF over 15 MiB rejected
    Given I completed Razorpay business details review for mock entity "private_limited"
    When I upload placeholder file "oversize_aoa_16mb" from mock documents to "Articles of Association"
    Then Razorpay should reject upload exceeding 15 MB for AOA

  @TC-RZ-NEG-SZ-006
  Scenario: Valid MOA and AOA under 15 MiB allow continue after government fetch wait
    Given I completed Razorpay business details review for mock entity "private_limited"
    When I upload placeholder file "moa" from mock documents
    And I upload placeholder file "aoa" from mock documents
    And I click "Continue" on Razorpay onboarding
    And I wait up to 90 seconds until Razorpay text "Fetching details" is not visible
    Then I should see heading "Select GSTIN"

  @TC-RZ-NEG-SZ-007
  Scenario: Signatory PAN JPG over 5 MiB rejected
    Given I reached Razorpay signatory PAN document upload for mock entity "private_limited"
    When I upload placeholder file "oversize_signatory_pan_jpg_6mb" from mock documents as signatory PAN
    Then Razorpay should reject upload exceeding 5 MB for signatory PAN

  @TC-RZ-NEG-SZ-008
  Scenario: Board resolution PDF over 15 MiB rejected
    Given I completed Razorpay business documents review for mock entity "private_limited"
    When I select "Board Resolution" on KYC authorisation document step
    And I upload placeholder file "oversize_board_resolution_16mb" from mock documents as board resolution
    Then Razorpay should reject upload exceeding 15 MB for board resolution