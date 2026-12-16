@razorpay @onboarding @selenium @regression
Feature: Business details — brand name and review
  Components: billing_label_component, business_details_step/review

  Background:
    Given Razorpay onboarding test data is loaded from "features/razorpay_onboarding/mock_data"
    And I reached Razorpay brand name step for mock entity "private_limited"

  @TC-RZ-BD-BRAND-001 @smoke
  Scenario: Select brand name shown on checkout preview
    Then Razorpay brand name options should match mock entity "private_limited"
    When I select brand name from mock entity "private_limited"
    Then checkout preview should show selected brand name from mock entity "private_limited"
    When I click "Continue" on Razorpay onboarding
    Then I should see heading "Review/ Edit Business details"

  @TC-RZ-BD-BRAND-002
  Scenario: Custom brand name via Other option
    When I select brand name option "Other"
    And I enter custom brand name "Acme Pay QA"
    And I click "Continue" on Razorpay onboarding
    Then review business details should show brand name "Acme Pay QA"

  @TC-RZ-BD-BRAND-003
  Scenario: Review screen lists editable business detail fields
    When I complete brand name for mock entity "private_limited"
    Then review business details should include:
      | field_label                    |
      | Select your Business Type      |
      | Select your Business Subtype   |
      | Upload your Business PAN       |
      | Add your Business PAN          |
      | Add your Business PAN Name     |
      | Add your Date of incorporation |
      | Select your brand name         |
    And each review row should have an edit action

  @TC-RZ-BD-BRAND-004
  Scenario: Edit PAN from review returns to PAN step
    When I complete brand name for mock entity "private_limited"
    And I edit review field "Add your Business PAN"
    Then the browser URL should contain "business_pan"
    When I enter business PAN from mock entity "private_limited"
    And I return to business details review for mock entity "private_limited"
    Then review should show PAN from mock entity "private_limited"

  @TC-RZ-BD-BRAND-005
  Scenario Outline: Brand name selection per mock entity
    Given I reached Razorpay brand name step for mock entity "<entity_key>"
    When I select brand name from mock entity "<entity_key>"
    And I click "Continue" on Razorpay onboarding
    Then review business details should show brand from mock entity "<entity_key>"

    Examples:
      | entity_key     |
      | llp            |
      | proprietorship |
      | partnership    |
      | trust          |
      | unregistered   |