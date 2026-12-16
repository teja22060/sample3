@razorpay @onboarding @selenium @regression
Feature: Business details — PAN upload, OCR, and manual confirmation
  Components: business_pan_document_ocr_component, business_pan_preview_component, business_name_preview_component

  Background:
    Given Razorpay onboarding test data is loaded from "features/razorpay_onboarding/mock_data"
    And I reached Razorpay business PAN upload for mock entity "private_limited"

  @TC-RZ-BD-PAN-001 @smoke
  Scenario: Upload valid business PAN PDF and continue
    When I upload placeholder file "business_pan" from mock documents
    Then Razorpay should show upload success for placeholder "business_pan"
    When I click "Continue" on Razorpay onboarding
    And I wait up to 45 seconds until Razorpay business PAN OCR upload processing completes
    Then I should see heading "Add your Business PAN"
    When I enter business PAN from mock entity "private_limited"
    And I click "Continue" on Razorpay onboarding
    And I wait up to 90 seconds until Razorpay business PAN name fetch completes or shows error
    Then I should see heading "Add your Business PAN Name"

  @TC-RZ-BD-PAN-002
  Scenario: PAN fourth character help matches Private Limited
    When I open Razorpay help "What does a Pvt. Ltd. PAN look like?"
    Then I should see text containing "4th character"
    And I should see text containing "C" for mock entity "private_limited"

  @TC-RZ-BD-PAN-003
  Scenario Outline: PAN fourth character expectation by entity
    Given I reached Razorpay business PAN upload for mock entity "<entity_key>"
    When I open PAN format help for subtype from mock entity "<entity_key>"
    Then PAN fourth character hint should match mock entity "<entity_key>" field "pan_fourth_char_expected"

    Examples:
      | entity_key        |
      | private_limited   |
      | llp               |
      | proprietorship    |
      | partnership       |
      | trust             |
      | huf               |
      | government        |
      | local_authority   |

  @TC-RZ-BD-PAN-004
  Scenario: Reject invalid file type on PAN upload
    When I upload placeholder file "invalid_type" from mock documents
    Then Razorpay should reject upload with format error for business PAN

  @TC-RZ-BD-PAN-005
  Scenario: Reject oversize business PAN PDF over 5 MiB
    When I upload placeholder file "oversize_business_pan_pdf_6mb" from mock documents
    Then Razorpay should reject upload exceeding 5 MB for business PAN

  @TC-RZ-BD-PAN-008
  Scenario: Reject oversize business PAN JPG over 5 MiB
    When I upload placeholder file "oversize_business_pan_jpg_6mb" from mock documents
    Then Razorpay should reject upload exceeding 5 MB for business PAN

  @TC-RZ-BD-PAN-006
  Scenario: Manual PAN name entry when CKYC name fetch fails
    When I upload placeholder file "business_pan" from mock documents
    And I click "Continue" on Razorpay onboarding
    And I enter business PAN from mock entity "private_limited"
    And I click "Continue" on Razorpay onboarding
    And Razorpay simulates PAN name fetch failure
    Then I should see text from mock CKYC field "pan_name_fetch_error_copy"
    When I enter legal name from mock entity "private_limited" in "Full name"
    And I click "Continue" on Razorpay onboarding
    Then Razorpay should accept PAN name from mock entity "private_limited"

  @TC-RZ-BD-PAN-007
  Scenario: View and delete uploaded PAN before continue
    When I upload placeholder file "business_pan" from mock documents
    And I click view on uploaded business PAN
    Then Razorpay document preview should open for placeholder "business_pan"
    When I delete uploaded business PAN
    Then Razorpay business PAN upload zone should be empty