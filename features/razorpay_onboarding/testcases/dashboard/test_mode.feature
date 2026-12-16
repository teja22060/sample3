@razorpay @onboarding @selenium @smoke @regression
Feature: Post-onboarding dashboard in Test Mode
  Host: dashboard.razorpay.com/app/dashboard

  Background:
    Given Razorpay dashboard is available
    And Razorpay onboarding test data is loaded from "features/razorpay_onboarding/mock_data"
    And I completed Razorpay payments onboarding through bank step for mock entity "private_limited"

  @TC-RZ-DASH-001
  Scenario: Test Mode banner and toggle are visible
    Then Razorpay dashboard should show Test Mode indicator
    And Razorpay dashboard Test Mode toggle should be enabled

  @TC-RZ-DASH-002
  Scenario: Welcome message references website product selection
    Then I should see text containing "welcome to Razorpay"
    And I should see text containing "Website"

  @TC-RZ-DASH-003
  Scenario: Complete onboarding CTA shown before live KYC approval
    Then I should see text containing "Complete your onboarding to accept payments"
    And I should see button "Complete Onboarding"
    When I click "Complete Onboarding"
    Then the browser URL should contain "onboarding" or "kyc"

  @TC-RZ-DASH-004
  Scenario: Test payment setup checklist visible
    Then I should see text containing "Test collecting payments"
    And I should see text containing "Set up your payment gateway"
    And progress should show "0/2" or updated completion for test checklist