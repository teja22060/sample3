@insurance @claims @smoke
Feature: Claims payout, settlement, and recovery
  NEFT = National Electronic Funds Transfer. IFSC = Indian Financial System Code (bank branch).
  TDS = Tax Deducted at Source; 194DA = Income Tax section for life insurance maturity/survival payouts.
  GST = Goods and Services Tax (if applicable on fees). See GLOSSARY.md.

  Background:
    Given the claims management system is available
    And payment rails "National Electronic Funds Transfer (NEFT)-India" are operational

  @TC-CLM-040
  Scenario: National Electronic Funds Transfer (NEFT) payout to nominee on approval
    Given claim "CLM-30001" is approved with net payable 4955000 INR
    And nominee bank account is verified with Indian Financial System Code (IFSC) valid
    When payout batch is executed
    Then payment status should be "Success"
    And claim status should be "Closed"
    And payment reference should be stored on claim

  @negative @TC-CLM-041
  Scenario: Payout rejected on IFSC and account mismatch
    Given nominee bank account fails penny-drop verification
    When payout is attempted
    Then payment status should be "Failed"
    And claim status should remain "Approved - Pending Payout"
    And failure reason should contain "Account verification"

  @TC-CLM-042
  Scenario: Tax Deducted at Source (TDS) per Income Tax Section 194DA where applicable
    Given approved claim is maturity or survival benefit category "Taxable"
    And gross payable is 1000000 INR with TDS rate 2 percent applicable
    When payout calculation is finalized
    Then TDS deduction line should be 20000 INR
    And net NEFT amount should be 980000 INR

  @regression @TC-CLM-043
  Scenario: Partial rider approval pays only approved rider lines
    Given base death claim is repudiated under exclusion
    And rider "ADB" remains payable on accident evidence
    When settlement is processed
    Then payout should include rider line "ADB" only
    And base cover payout amount should be 0 INR

  @negative @TC-CLM-044
  Scenario: Payment reversal creates recovery task on bank return
    Given payout was marked "Success" for claim "CLM-30002"
    When bank returns NEFT with reason "Account Closed"
    Then payment status should be "Reversed"
    And recovery task should be created with priority "High"
    And claim status should be "Approved - Pending Payout"