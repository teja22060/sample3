@razorpay @onboarding @selenium @regression @slow
Feature: End-to-end onboarding variants by business entity type
  Exercises document and KYC differences beyond the Private Limited screenshot path.

  Background:
    Given Razorpay onboarding test data is loaded from "features/razorpay_onboarding/mock_data"
    And I completed Razorpay auth for mock user "user_alpha" with country "India"

  @TC-RZ-E2E-ENT-001
  Scenario Outline: Complete onboarding for registered entity type
    When I complete Razorpay merchant profiling for mock entity "<entity_key>"
    And I complete Razorpay business details milestone for mock entity "<entity_key>"
    And I complete Razorpay business documents milestone for mock entity "<entity_key>"
    And I complete Razorpay KYC milestone for mock entity "<entity_key>"
    Then Razorpay onboarding submission should succeed for mock entity "<entity_key>"
    And the browser URL should contain "dashboard.razorpay.com"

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
      | huf               |
      | government        |
      | judicial_person   |
      | local_authority   |

  @TC-RZ-E2E-ENT-002
  Scenario: Unregistered merchant minimal path
    When I complete Razorpay merchant profiling for mock entity "unregistered"
    And I complete Razorpay business details milestone for mock entity "unregistered"
    And I complete Razorpay business documents milestone for mock entity "unregistered"
    And I complete Razorpay KYC milestone for mock entity "unregistered"
    Then Razorpay onboarding submission should succeed for mock entity "unregistered"