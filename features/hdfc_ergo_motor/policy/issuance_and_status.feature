@hdfc_ergo @motor @selenium @regression
Feature: Policy issuance and status
  After successful payment, policy number is generated and status is trackable (100% progress).

  Background:
    Given the HDFC ERGO motor portal is available
    And I have completed HDFC ERGO motor payment with status "Success"

  @TC-HE-POL-001
  Scenario: Policy confirmation shows success and policy number
    Then I should see the HDFC ERGO heading "Policy Issued" or "Thank You"
    And the HDFC ERGO journey progress should show "100"
    And HDFC ERGO policy number should match pattern "^[A-Z0-9/-]{8,}$"
    And HDFC ERGO policy status should be "Issued" or "Active"
    And HDFC ERGO payment status should remain "Success"
    And I should see the HDFC ERGO control "Download Policy"

  @TC-HE-POL-002
  Scenario: Policy document lists premium and GST as per payment
    When I download the HDFC ERGO policy PDF
    Then the HDFC ERGO policy document should show total premium including GST
    And the HDFC ERGO policy document should show registration number "KA42M4897"
    And the HDFC ERGO policy document should show plan type "Comprehensive"

  @TC-HE-POL-003
  Scenario: Track policy status from customer portal
    Given HDFC ERGO policy number is stored from confirmation
    When I open HDFC ERGO policy status lookup
    And I search by policy number and proposer mobile
    Then HDFC ERGO policy status should be "Active"
    And HDFC ERGO payment status for the policy should be "Success"

  @TC-HE-POL-004 @negative
  Scenario: Failed payment does not create active policy
    Given HDFC ERGO payment status is "Failed"
    When I attempt HDFC ERGO policy status lookup for the quote reference
    Then HDFC ERGO policy status should be "Not Issued" or absent
    And HDFC ERGO policy number should not be issued

  @TC-HE-POL-005
  Scenario: Email and SMS acknowledgements sent for successful issuance
    Then HDFC ERGO issuance channel "Email" should show status "Sent"
    And HDFC ERGO issuance channel "SMS" should show status "Sent" or "Queued"