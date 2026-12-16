@razorpay @onboarding @selenium @regression
Feature: KYC — registered address and settlement bank account
  Components: indian_business_registration_address_component, bank_account_component

  Background:
    Given Razorpay onboarding test data is loaded from "features/razorpay_onboarding/mock_data"
    And I completed signatory CKYC for mock entity "private_limited"

  @TC-RZ-KYC-ADDR-001 @smoke
  Scenario: Confirm registered address same as operational
    Then I should see heading "Review Registered Business Address"
    And I should see address from mock entity "private_limited"
    When I check "Current Operational address is same as registered"
    And I click "Confirm" on Razorpay onboarding
    Then I should see heading "Add your Bank details"

  @TC-RZ-KYC-ADDR-002
  Scenario: Different operational address for partnership entity
    Given I completed signatory CKYC for mock entity "partnership"
    Then I should see address from mock entity "partnership"
    When I uncheck "Current Operational address is same as registered"
    And I enter operational address from mock entity "partnership"
    And I click "Confirm" on Razorpay onboarding
    Then Razorpay should save distinct operational address from mock entity "partnership"

  @TC-RZ-KYC-BANK-001 @smoke
  Scenario: Add valid business bank account
    When I enter settlement account "acct_acme_primary" from mock bank data
    And I click "Continue" on Razorpay onboarding
    And I wait up to 90 seconds until Razorpay bank account verification completes or next step loads
    Then Razorpay should accept bank details for legal name from mock entity "private_limited"

  @TC-RZ-KYC-BANK-002
  Scenario: RazorpayX payroll interest checkbox optional
    When I am on Razorpay bank details for mock entity "private_limited"
    Then I should see text containing "RazorpayX"
    When I leave "I am interested in opening a RazorpayX Account" unchecked
    And I enter settlement account "acct_acme_primary" from mock bank data
    And I click "Continue" on Razorpay onboarding
    Then Razorpay onboarding should proceed without RazorpayX mandate

  @TC-RZ-KYC-BANK-003
  Scenario: Invalid IFSC rejected
    When I enter settlement account "wrong_ifsc" from mock bank invalid data
    And I click "Continue" on Razorpay onboarding
    Then Razorpay should show error containing text from mock bank "wrong_ifsc"

  @TC-RZ-KYC-BANK-004
  Scenario Outline: Bank account for different entities
    Given I completed signatory CKYC for mock entity "<entity_key>"
    And I confirmed registered address for mock entity "<entity_key>"
    When I enter default settlement account for mock entity "<entity_key>"
    And I click "Continue" on Razorpay onboarding
    Then Razorpay bank verification should reference legal name from mock entity "<entity_key>"

    Examples:
      | entity_key     |
      | llp            |
      | proprietorship |
      | partnership    |
      | trust          |