@razorpay @onboarding @selenium @regression
Feature: Onboarding milestone sidebar and progress states

  Background:
    Given Razorpay onboarding test data is loaded from "features/razorpay_onboarding/mock_data"
    And I reached Razorpay onboarding business details for mock entity "private_limited"

  @TC-RZ-NAV-001
  Scenario: Sidebar shows milestone order
    Then Razorpay onboarding sidebar should list milestones:
      | milestone          | state     |
      | Basic details      | completed |
      | Business details   | active    |
      | KYC details        | pending   |

  @TC-RZ-NAV-002
  Scenario: Business documents appears after business details complete
    When I complete Razorpay business details milestone for mock entity "private_limited"
    Then Razorpay onboarding sidebar should include milestone "Business documents"
    And milestone "Business details" should be completed in sidebar

  @TC-RZ-NAV-003
  Scenario: Test Mode toggle on onboarding chrome
    Then Razorpay onboarding footer should show Test Mode toggle
    When I enable Razorpay onboarding Test Mode toggle
    Then Razorpay onboarding should indicate test mode is on

  @TC-RZ-NAV-004
  Scenario: Promotional zero platform fee banner
    Then I should see banner text containing "ZERO"
    And I should see banner text containing "Platform Fees"

  @TC-RZ-NAV-005
  Scenario: Back navigation respects milestone stack
    When I click "Back" on Razorpay onboarding
    Then Razorpay should navigate to previous onboarding sub-step without losing mock session