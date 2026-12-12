@hdfc_ergo @motor @selenium @regression @payment_test_mode
Feature: Payment gateway
  Pay total premium via card/UPI/netbanking; handle success, failure, and pending (~85% progress).

  Background:
    Given the HDFC ERGO motor portal is available
    And I have an HDFC ERGO motor quote at payment step with accepted declarations
    And HDFC ERGO payment gateway is in UAT test mode

  @TC-HE-PAY-001
  Scenario: Payment page shows amount due matching review total
    Then I should see the HDFC ERGO heading "Payment"
    And the HDFC ERGO journey progress should show "85"
    And the HDFC ERGO payment amount due should equal the HDFC ERGO stored review premium
    And the HDFC ERGO payment amount due should show tax note "Inclusive of GST"

  @TC-HE-PAY-002
  Scenario: Successful card payment in test mode
    When I select HDFC ERGO payment method "Credit Card"
    And I enter HDFC ERGO test card details for successful authorization
    And I click the HDFC ERGO "Pay Now" button
    And I wait up to 120 seconds for HDFC ERGO payment processing to complete
    Then the browser URL should contain "/policy-confirmation"
    And HDFC ERGO payment status should be "Success"

  @TC-HE-PAY-003 @negative
  Scenario: Declined card shows failure status without policy number
    When I select HDFC ERGO payment method "Credit Card"
    And I enter HDFC ERGO test card details for declined authorization
    And I click the HDFC ERGO "Pay Now" button
    Then HDFC ERGO payment status should be "Failed"
    And I should see HDFC ERGO message containing "payment failed"
    And HDFC ERGO policy number should not be issued

  @TC-HE-PAY-004
  Scenario: Payment abandoned returns to review with quote intact
    When I click the HDFC ERGO payment "Cancel" or browser back control
    Then HDFC ERGO payment status should be "Abandoned" or unset
    And the browser URL should contain "/review"
    And the HDFC ERGO footer premium amount should equal the HDFC ERGO stored review premium

  @TC-HE-PAY-005
  Scenario: UPI intent flow shows pending then success in test mode
    When I select HDFC ERGO payment method "UPI"
    And I submit HDFC ERGO test UPI VPA for success
    Then HDFC ERGO payment status should become "Pending" while awaiting confirmation
    When HDFC ERGO test harness confirms UPI callback
    Then HDFC ERGO payment status should be "Success"