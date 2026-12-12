@insurance @claims @regression
Feature: Death claim adjudication — base cover and nominee payout
  Adjudication = formal claims decision after investigation.
  Contestability period = initial policy years when insurer may review application disclosures.
  Repudiation = claim rejected with no liability (e.g. suicide exclusion within exclusion window).
  Sum assured = base death benefit; loan/principal deducted before net payable.
  Nominee = registered payee. INR = Indian Rupees. See GLOSSARY.md.

  Background:
    Given the claims management system is available
    And claim "CLM-10001" is in status "Registered" for policy "POL-100200"

  @TC-CLM-010
  Scenario: Approve natural death claim within contestability after clean underwriting
    Given date of death cause is "Natural" and policy contestability period has expired
    And sum assured is 5000000 INR with no outstanding loan
    When assessor completes investigation with outcome "No adverse finding"
    And medical cause of death certificate is verified
    Then claim decision should be "Approved"
    And approved base benefit should be 5000000 INR
    And claim status should be "Approved - Pending Payout"

  @TC-CLM-011
  Scenario: Death claim under contestability referred to underwriting review
    Given policy is within first 24 months contestability period
    And date of death cause is "Natural" with undeclared medical history flag
    When assessor marks investigation "Refer to Underwriting"
    Then claim status should be "Under Investigation"
    And payout should be blocked with hold reason "Contestability review"

  # Repudiation = claim rejected; suicide exclusion = product clause limiting early suicide cover
  @negative @TC-CLM-012
  Scenario: Suicide exclusion within first policy year repudiates base cover
    Given policy year is 1 and suicide exclusion applies for 12 months
    And cause of death is "Suicide" within exclusion window
    When adjudication is completed
    Then claim decision should be "Repudiated"
    And repudiation reason should contain "Suicide exclusion"
    And rider claims should be evaluated separately per rider wording

  @TC-CLM-013
  Scenario: Outstanding premium deducted from death benefit
    Given approved base benefit is 5000000 INR
    And outstanding premium due is 45000 INR
    When payout calculation is run
    Then net payable should be 4955000 INR
    And deduction line "Outstanding Premium" should be 45000 INR

  @TC-CLM-014
  Scenario: Policy loan and interest deducted from death benefit
    Given approved base benefit is 5000000 INR
    And policy loan principal is 200000 INR with accrued interest 12000 INR
    When payout calculation is run
    Then net payable should be 4788000 INR

  @TC-CLM-015
  Scenario: Split nominee payout by percentage shares
    Given nominees "Priya Kumar" 70 percent and "Child Trust" 30 percent are active
    And net payable is 5000000 INR
    When payout instructions are generated
    Then payee "Priya Kumar" should receive 3500000 INR
    And payee "Child Trust" should receive 1500000 INR