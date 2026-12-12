@insurance @claims @smoke
Feature: Claims — First Notice of Loss (FNOL) and registration
  FNOL = First Notice of Loss (initial claim intimation to the insurer).
  DOD = Date of Death (event date for mortality claims). CLM = claim number prefix.
  In-force = policy active and covering risk. Surrendered = policy voluntarily closed before death.
  Nominee = person designated to receive claim proceeds. See GLOSSARY.md.

  Background:
    Given the claims management system is available
    And business calendar "India-IST" is active

  @TC-CLM-001
  Scenario: Register death First Notice of Loss (FNOL) for primary life assured
    Given in-force policy "POL-100200" with primary insured "Rajesh Kumar"
    And nominee "Priya Kumar" is registered with share 100 percent
    When First Notice of Loss (FNOL) is submitted with event type "Death" for insured role "Primary"
    And date of death (DOD) is a valid past date within coverage period
    Then claim number should be generated with prefix "CLM"
    And claim status should be "Registered"
    And claim type should be "Death - Primary Life"

  @TC-CLM-002
  Scenario: Register death FNOL for secondary insured on joint life policy
    Given in-force joint life policy "POL-100201" with secondary insured "Priya Kumar"
    When FNOL is submitted with event type "Death" for insured role "Secondary"
    Then claim type should be "Death - Secondary Life"
    And claim should link secondary insured customer ID
    And rider evaluation flag should be "Pending"

  @negative @TC-CLM-003
  Scenario: FNOL rejected when policy number does not exist
    When FNOL is submitted for policy "POL-INVALID" and event "Death"
    Then registration should fail with error containing "Policy not found"
    And no claim number should be generated

  @negative @TC-CLM-004
  Scenario: FNOL rejected when date of death before policy risk commencement
    Given in-force policy "POL-100200" commenced on "2020-01-01"
    When FNOL is submitted with date of death "2019-12-15"
    Then registration should fail with error containing "Outside coverage period"

  @negative @TC-CLM-005
  Scenario: FNOL rejected when policy is surrendered before event date
    Given policy "POL-100300" was surrendered on "2024-06-01"
    When FNOL is submitted with date of death "2024-08-01"
    Then registration should fail with error containing "Policy not in force"

  @regression @TC-CLM-006
  Scenario: Duplicate FNOL for same insured and date of death is blocked
    Given claim "CLM-9001" already exists for policy "POL-100200" and date of death "2025-03-10"
    When FNOL is submitted again for the same policy date of death and insured role "Primary"
    Then registration should fail with error containing "Duplicate claim"

  @regression @TC-CLM-007
  Scenario: Mandatory fields missing on FNOL returns field-level validation
    Given in-force policy "POL-100200"
    When FNOL is submitted without date of death and without informant contact number
    Then registration should fail with validation on "dateOfDeath"
    And registration should fail with validation on "informantMobile"