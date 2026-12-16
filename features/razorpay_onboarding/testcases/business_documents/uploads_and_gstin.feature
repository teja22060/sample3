@razorpay @onboarding @selenium @regression
Feature: Business documents — MOA, AOA, entity-specific docs, and GSTIN
  Components: moa_and_aoa_component, gstin_suggested_component, business_documents_step/review

  Background:
    Given Razorpay onboarding test data is loaded from "features/razorpay_onboarding/mock_data"
    And I completed Razorpay business details review for mock entity "private_limited"

  @TC-RZ-DOC-001 @smoke
  Scenario: Private Limited uploads MOA and AOA
    Then I should see heading "Upload Additional Documents"
    When I upload placeholder file "moa" from mock documents
    And I upload placeholder file "aoa" from mock documents
    And I click "Continue" on Razorpay onboarding
    Then Razorpay may show "Fetching details" on business documents
    And I wait up to 90 seconds until Razorpay text "Fetching details" is not visible
    And within 90 seconds I should see heading "Select GSTIN"

  @TC-RZ-DOC-002
  Scenario: Select suggested GSTIN and review documents
    When I upload required business documents for mock entity "private_limited"
    And I click "Continue" on Razorpay onboarding
    When I select suggested GSTIN from mock entity "private_limited"
    And I click "Continue" on Razorpay onboarding
    Then I should see heading "Review/ Edit"
    And I should see subheading "Business documents"
    And review should list MOA and AOA placeholders from mock documents
    And review should show GSTIN from mock entity "private_limited"

  @TC-RZ-DOC-003
  Scenario: Enter different GSTIN manually
    When I upload required business documents for mock entity "private_limited"
    And I click "Continue" on Razorpay onboarding
    When I choose "Enter a different GSTIN"
    And I enter GSTIN field "gstin_alternate_manual" from mock entity "private_limited"
    And I click "Continue" on Razorpay onboarding
    Then review should show GSTIN field "gstin_alternate_manual" from mock entity "private_limited"

  @TC-RZ-DOC-004
  Scenario: MOA and AOA help panels
    When I open "What are MOA and AOA?"
    Then I should see text containing "FORM INC 33"
    And I should see text containing "FORM INC 34"

  @TC-RZ-DOC-005
  Scenario: Reject invalid extension on MOA upload
    When I upload placeholder file "invalid_type" from mock documents to "Memorandum of Association"
    Then Razorpay should reject MOA upload with format error

  @TC-RZ-DOC-006
  Scenario Outline: Document requirements by entity type
    Given I completed Razorpay business details review for mock entity "<entity_key>"
    Then business documents required list for mock entity "<entity_key>" should be enforced
    When I upload required business documents for mock entity "<entity_key>"
    And I complete GSTIN step for mock entity "<entity_key>"
    Then business documents review should reflect mock entity "<entity_key>"

    Examples:
      | entity_key        |
      | private_limited   |
      | public_limited    |
      | section_8_company |
      | llp               |
      | partnership       |
      | proprietorship    |
      | trust             |
      | society           |
      | government        |
      | unregistered      |

  @TC-RZ-DOC-007
  Scenario: LLP uploads agreement instead of MOA and AOA
    Given I completed Razorpay business details review for mock entity "llp"
    Then Razorpay should not require MOA upload for mock entity "llp"
    And Razorpay should not require AOA upload for mock entity "llp"
    When I upload placeholder file "llp_agreement" from mock documents
    And I complete GSTIN step for mock entity "llp"
    Then business documents review should include placeholder "llp_agreement"

  @TC-RZ-DOC-008
  Scenario: Continue disabled until required uploads complete
    When I upload placeholder file "moa" from mock documents only
    Then Razorpay "Continue" on business documents should be disabled or show validation

  @TC-RZ-DOC-009
  Scenario: MOA over 15 MiB rejected before government GST fetch
    When I upload placeholder file "oversize_moa_16mb" from mock documents to "Memorandum of Association"
    Then Razorpay should reject upload exceeding 15 MB for MOA
    And Razorpay should not show text "Fetching details"

  @TC-RZ-DOC-010
  Scenario: AOA over 15 MiB rejected
    When I upload placeholder file "oversize_aoa_16mb" from mock documents to "Articles of Association"
    Then Razorpay should reject upload exceeding 15 MB for AOA

  @TC-RZ-DOC-011
  Scenario: MOA and AOA valid upload then wait for GST registry fetch
    When I upload placeholder file "moa" from mock documents
    And I upload placeholder file "aoa" from mock documents
    And I click "Continue" on Razorpay onboarding
    And I wait up to 90 seconds until Razorpay text "Fetching details" is not visible
    And I wait up to 60 seconds until Razorpay GSTIN suggestions or manual GSTIN entry is visible
    Then I should see heading "Select GSTIN"