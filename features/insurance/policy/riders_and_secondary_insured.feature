@insurance @policy @rider @smoke
Feature: Riders — benefit rules when secondary insured is present
  Rider = optional cover on top of base policy. Terms used here:
  ADB = Accidental Death Benefit; CI = Critical Illness; WOP = Waiver of Premium;
  HOSP_CASH = Hospital Cash (daily hospitalization benefit); TPD = Total Permanent Disability;
  JL = Joint life (primary + secondary life assured). Repudiated = claim/benefit formally rejected.
  See GLOSSARY.md for NEFT, FNOL, KYC, and other terms used in claims features.

  Background:
    Given the insurance core policy system is available
    And rider master "Standard Life Rider Pack 2024" is loaded

  @TC-RDR-001
  Scenario: Accidental Death Benefit (ADB) rider pays on primary life assured death only
    Given in-force policy with primary "Rajesh Kumar" and rider "ADB" sum assured 2000000 INR
    And secondary insured "Priya Kumar" is not covered under Accidental Death Benefit (ADB) per schedule
    When life event "Death" is recorded for insured role "Primary" with cause "Accident"
    Then ADB rider should be "Payable"
    And ADB benefit amount should be 2000000 INR in addition to base sum assured

  @TC-RDR-002
  Scenario: ADB rider not payable on secondary insured death when rider covers primary only
    Given in-force policy with primary "Rajesh Kumar" and secondary "Priya Kumar"
    And rider "ADB" is attached with coverage scope "Primary Life Only"
    When life event "Death" is recorded for insured role "Secondary" with cause "Accident"
    Then ADB rider should be "Not Payable"
    And claim should evaluate base cover only if secondary had separate base cover zero

  @TC-RDR-003
  Scenario: Joint life ADB rider pays when secondary insured dies in accident
    Given in-force joint life policy with primary "Rajesh Kumar" and secondary "Priya Kumar"
    And rider "ADB" is attached with coverage scope "Primary and Secondary"
    And rider schedule sets secondary ADB sum assured to 1000000 INR
    When life event "Death" is recorded for insured role "Secondary" with cause "Accident"
    Then ADB rider should be "Payable"
    And ADB benefit amount should be 1000000 INR
    And base death benefit for secondary life should follow joint life schedule

  @TC-RDR-004
  Scenario: Critical Illness rider benefit amount reduces when secondary insured is added mid-term
    Given in-force policy with primary "Rajesh Kumar" and CI rider sum assured 1500000 INR at issue
    When endorsement adds secondary insured "Priya Kumar" and product reprices CI exposure
    Then CI rider sum assured should be updated to 1200000 INR per repricing table
    And endorsement documents should show revised CI premium
    And claims registered before endorsement should use prior sum assured 1500000 INR

  @TC-RDR-005
  Scenario: Waiver of Premium rider triggers on primary disability not secondary
    Given in-force policy with primary "Rajesh Kumar" and secondary "Priya Kumar"
    And rider "WOP" covers premium waiver on total permanent disability of primary life
    When disability claim is filed for insured role "Secondary" with diagnosis "TPD"
    Then WOP rider should be "Not Payable"
    And premium due status should remain "Premium Paying"

  @TC-RDR-006
  Scenario: Waiver of Premium triggers when primary becomes totally permanently disabled
    Given in-force policy with rider "WOP" active
    When disability claim is filed for insured role "Primary" with approved medical "TPD"
    Then WOP rider should be "Payable"
    And future base premium should be waived from waiver effective date
    And rider premiums for non-waived riders should follow product rules

  @TC-RDR-007 @negative
  Scenario: CI rider repudiated when survival period not met
    Given in-force policy with CI rider for primary "Rajesh Kumar"
    When CI claim is filed for diagnosis "Cancer" with survival period requirement 30 days
    And insured survival is 18 days from diagnosis date
    Then CI rider decision should be "Repudiated"
    And repudiation reason should contain "Survival period"

  @TC-RDR-008
  Scenario Outline: Rider sum assured varies by insured role on joint life policy
    Given in-force joint life policy with primary and secondary insured
    And rider "<rider_code>" is attached with schedule "<schedule_id>"
    When claim is initiated for insured role "<insured_role>" and event "<event>"
    Then rider payability should be "<payable>"
    And rider benefit amount should be <benefit_inr> INR

    # rider_code: ADB=Accidental Death Benefit, CI=Critical Illness, HOSP_CASH=Hospital Cash
    # schedule_id: JL=Joint life product schedule
    Examples:
      | rider_code | schedule_id   | insured_role | event            | payable      | benefit_inr |
      | ADB        | JL-ADB-SPLIT  | Primary      | Accidental Death | Payable      | 2000000     |
      | ADB        | JL-ADB-SPLIT  | Secondary    | Accidental Death | Payable      | 1000000     |
      | CI         | JL-CI-PRIMARY | Secondary    | Critical Illness | Not Payable  | 0           |
      | CI         | JL-CI-PRIMARY | Primary      | Critical Illness | Payable      | 1500000     |
      | HOSP_CASH  | JL-HC-BOTH    | Secondary    | Hospitalization  | Payable      | 5000        |