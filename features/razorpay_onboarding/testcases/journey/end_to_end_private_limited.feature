@razorpay @onboarding @selenium @regression @slow @smoke
Feature: End-to-end Razorpay Payments onboarding — Private Limited (reference path)
  Mirrors screenshot order 01–40 using mock entity private_limited only.

  @TC-RZ-E2E-PL-001
  Scenario: Full onboarding from country selection to Test Mode dashboard
    Given Razorpay onboarding test data is loaded from "features/razorpay_onboarding/mock_data"
    And I completed Razorpay auth for mock user "user_alpha" with country "India"
    When I complete Razorpay merchant profiling for mock entity "private_limited"
    And I wait up to 90 seconds until Razorpay onboarding hub spinner is not visible
    And I complete Razorpay business details milestone for mock entity "private_limited"
    And I complete Razorpay business documents milestone for mock entity "private_limited"
    And I complete Razorpay KYC milestone for mock entity "private_limited"
    Then the browser URL should contain "dashboard.razorpay.com"
    And Razorpay dashboard should show Test Mode indicator
    And I should see text containing "Test collecting payments"