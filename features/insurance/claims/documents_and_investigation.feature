@insurance @claims @regression
Feature: Claims documents, investigation, and compliance
  KYC = Know Your Customer (identity proof for payees). FIR = First Information Report (police, accidents).
  PM = Post-mortem (autopsy) report. Aadhaar = Indian national ID often used in KYC.
  Misrepresentation = incorrect disclosure at proposal stage. Repudiation = claim rejected.
  See GLOSSARY.md.

  Background:
    Given the claims management system is available
    And document checklist template "Death-Standard" version 3 is active

  @TC-CLM-030
  Scenario: Death claim document checklist for natural cause
    Given claim "CLM-20001" event type "Death" cause "Natural"
    When document tracker is initialized
    Then mandatory documents should include "Death Certificate"
    And mandatory documents should include "Claim Form"
    And mandatory documents should include "Nominee KYC"
    And mandatory documents should include "Bank Account Proof"
    And optional documents may include "Hospital Treatment Summary"

  # FIR = First Information Report; PM = Post-mortem report
  @TC-CLM-031
  Scenario: Accidental death adds police FIR and post-mortem (PM) to mandatory list
    Given claim "CLM-20002" cause category "Accident"
    When document tracker is initialized
    Then mandatory documents should include "First Information Report (FIR)"
    And mandatory documents should include "Post Mortem Report (PM)"

  @negative @TC-CLM-032
  Scenario: Payout blocked when mandatory document is missing
    Given claim "CLM-20001" has all documents except "Nominee KYC"
    When assessor attempts approval
    Then approval should be blocked with reason containing "Mandatory documents incomplete"

  @TC-CLM-033
  Scenario: High-value claim above 1 crore INR triggers enhanced investigation
    Given claim sum assured is 15000000 INR
    When claim is registered
    Then investigation level should be "Enhanced"
    And assignee role should be "Senior Claims Investigator"

  @TC-CLM-034 @negative
  Scenario: Expired identity document fails nominee KYC validation
    Given nominee submits Aadhaar with expiry date in the past
    When KYC verification is run
    Then KYC status should be "Failed"
    And failure reason should contain "Document expired"

  @TC-CLM-035
  Scenario: Investigator adverse finding downgrades claim to repudiation
    Given claim is under standard investigation
    When investigator records finding "Material misrepresentation - smoking habit"
    And underwriting concurs misrepresentation
    Then claim decision should be "Repudiated"
    And correspondence template "Repudiation - Misrepresentation" should be generated