@razorpay @onboarding @selenium @regression
Feature: Business details — registration category and subtype
  Milestone: business_details_step (business_type_component, business_subtype_component)

  Background:
    Given Razorpay onboarding test data is loaded from "features/razorpay_onboarding/mock_data"
    And I reached Razorpay onboarding business details for mock entity "private_limited"

  @TC-RZ-BD-001 @smoke
  Scenario: Registered merchant selects Private Limited subtype
    When I select business registration category "Registered"
    And I click "Continue" on Razorpay onboarding
    Then I should see heading "Select your Business Subtype"
    When I select business subtype "Private Limited"
    Then Razorpay should show subtype description for "Private Limited"
    When I click "Continue" on Razorpay onboarding
    Then the browser URL should contain "business_pan"

  @TC-RZ-BD-002
  Scenario Outline: All registered subtypes are selectable once
    When I select business registration category "Registered"
    And I click "Continue" on Razorpay onboarding
    When I select business subtype "<subtype>"
    And I click "Continue" on Razorpay onboarding
    Then Razorpay onboarding should advance past subtype step for "<subtype>"

    Examples:
      | subtype              |
      | Proprietorship       |
      | Partnership          |
      | Private Limited      |
      | Public Limited       |
      | LLP                  |
      | Trust                |
      | Society              |
      | HUF                  |
      | Government           |
      | Judicial Person      |
      | Local Authority      |
      | Section 8 Company    |

  @TC-RZ-BD-003
  Scenario: Change registration category from Registered to Unregistered
    When I select business registration category "Registered"
    And I click "Continue" on Razorpay onboarding
    When I click "Change" next to registration category
    And I select business registration category "Unregistered"
    And I click "Continue" on Razorpay onboarding
    Then Razorpay unregistered flow should show reduced document requirements

  @TC-RZ-BD-004
  Scenario: Unregistered path uses mock unregistered entity
    Given I reached Razorpay onboarding business details for mock entity "unregistered"
    When I select business registration category "Unregistered"
    And I click "Continue" on Razorpay onboarding
    And I complete business PAN steps for mock entity "unregistered"
    Then business documents step should not require MOA or AOA for mock entity "unregistered"

  @TC-RZ-BD-005
  Scenario: Subtype loading skeleton appears before options
    When I select business registration category "Registered"
    And I click "Continue" on Razorpay onboarding
    Then Razorpay onboarding may show subtype loading skeleton
    And I wait up to 60 seconds until Razorpay business subtype options are visible
    And within 60 seconds subtype options should be visible

  @TC-RZ-BD-006
  Scenario: Back from subtype returns to registration category
    When I select business registration category "Registered"
    And I click "Continue" on Razorpay onboarding
    When I click "Back" on Razorpay onboarding
    Then I should see heading "Select your Business Type"