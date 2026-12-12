@insurance @claims @rider @smoke
Feature: Rider claims when secondary insured is on policy
  FNOL = First Notice of Loss. ADB = Accidental Death Benefit. CI = Critical Illness.
  WOP = Waiver of Premium. HOSP_CASH = Hospital Cash. ICU = Intensive Care Unit.
  Joint life (JL) = primary + secondary life assured on one policy. See GLOSSARY.md.

  Background:
    Given the claims management system is available
    And joint life policy "POL-JL-5001" is in force with primary "Rajesh Kumar" and secondary "Priya Kumar"

  @TC-CLM-020
  Scenario: Primary accidental death triggers base cover plus Accidental Death Benefit (ADB)
    Given rider "ADB" coverage scope is "Primary and Secondary" with primary ADB 2000000 INR
    When First Notice of Loss (FNOL) is registered for death of "Primary" with cause "Road Accident"
    And police FIR and post-mortem are uploaded
    Then rider claim line "ADB" should be "Payable" for amount 2000000 INR
    And total claim valuation should include base sum assured plus rider amount

  @TC-CLM-021
  Scenario: Secondary accidental death triggers secondary ADB amount not primary ADB amount
    Given rider schedule sets secondary ADB sum assured 1000000 INR and primary ADB 2000000 INR
    When FNOL is registered for death of "Secondary" with cause "Road Accident"
    Then rider claim line "ADB" should be "Payable" for amount 1000000 INR
    And rider claim line "ADB" should not use amount 2000000 INR

  @TC-CLM-022 @negative
  Scenario: Natural death does not trigger ADB rider for secondary insured
    Given rider "ADB" requires cause category "Accident"
    When FNOL is registered for death of "Secondary" with cause "Natural - Cardiac Arrest"
    Then rider claim line "ADB" should be "Not Payable"
    And repudiation reason for ADB should contain "Cause not covered"

  @TC-CLM-023
  Scenario: CI rider on primary only is not evaluated for secondary CI event
    Given rider "CI" is attached with scope "Primary Life Only"
    When FNOL is registered with event type "Critical Illness" for insured role "Secondary"
    Then system should reject FNOL with error containing "No CI coverage for secondary life"
    And no rider claim line should be created for "CI"

  @TC-CLM-024
  Scenario: Hospital cash rider pays per day limit for secondary hospitalization
    Given rider "HOSP_CASH" covers both lives with 5000 INR per day max 30 days for secondary
    When claim is registered for hospitalization of "Secondary" for 7 admitted days with ICU
    Then rider claim line "HOSP_CASH" should be "Payable" for amount 35000 INR

  @TC-CLM-025
  Scenario: WOP rider does not duplicate when base death claim already approved for same life
    Given death claim for "Primary" is approved and policy is terminated
    When separate disability WOP request is filed for same "Primary" after death date
    Then WOP rider request should be "Closed - Obsolete"
    And reason should contain "Life assured deceased"

  @TC-CLM-026
  Scenario: Rider benefit after secondary removal endorsement uses historical attachment rules
    Given secondary insured was removed by endorsement effective "2024-01-01"
    And death of removed secondary occurs on "2024-06-01"
    When FNOL is submitted for former secondary life
    Then registration should fail with error containing "No coverage for insured on event date"