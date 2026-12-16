@razorpay @onboarding @selenium @regression
Feature: Razorpay account auth and country of incorporation
  Covers accounts.razorpay.com country selection before easy.razorpay.com onboarding.
  Mock users: features/razorpay_onboarding/mock_data/users.json

  Background:
    Given Razorpay accounts and easy onboarding hosts are reachable
    And Razorpay onboarding test data is loaded from "features/razorpay_onboarding/mock_data"

  @TC-RZ-AUTH-001 @smoke
  Scenario: Merchant selects India as country of incorporation
    Given I am on Razorpay auth with a fresh signup session for mock user "user_alpha"
    When I open the country of incorporation selector
    Then Razorpay country options should include:
      | country         |
      | India           |
      | Singapore       |
      | United States   |
    When I select country "India"
    And I click "Continue" on Razorpay auth
    Then the browser URL should contain "easy.razorpay.com"

  @TC-RZ-AUTH-002
  Scenario: Merchant changes email before country selection
    Given I am on Razorpay auth with signup session for mock user "user_beta"
    When I click "Change" next to the signup email
    And I enter mock user email "user_alpha" in Razorpay auth
    Then Razorpay auth should show email from mock user "user_alpha"
    When I select country "India"
    And I click "Continue" on Razorpay auth
    Then the browser URL should contain "easy.razorpay.com"

  @TC-RZ-AUTH-003
  Scenario Outline: Country selection gates onboarding region
    Given I am on Razorpay auth with a fresh signup session for mock user "user_alpha"
    When I select country "<country>"
    And I click "Continue" on Razorpay auth
    Then Razorpay should route to onboarding appropriate for "<country>"

    Examples:
      | country         |
      | India           |
      | Singapore       |
      | United States   |

  @TC-RZ-AUTH-004
  Scenario: Privacy policy and terms links are visible before continue
    Given I am on Razorpay auth with a fresh signup session for mock user "user_alpha"
    Then I should see text containing "privacy policy"
    And I should see text containing "terms of use"