@insurance @policy @smoke
Feature: Policy life assured — primary and secondary insured
  A life policy has one primary life assured (main life covered) and may attach a secondary life assured
  (often spouse on a joint life / JL structure). Sum assured = guaranteed death benefit on base cover.
  KYC = Know Your Customer identity checks. INR = Indian Rupees.
  Endorsement = contractual mid-term change to the policy. Rider = optional add-on benefit (see riders features).
  See GLOSSARY.md for all abbreviations.

  Background:
    Given the insurance core policy system is available
    And standard product catalog "IndiaFirst Term Plus" is loaded
    And Know Your Customer (KYC) verification service returns success for test identities

  # TERM20 = example term life product (20-year term). Life assured = person whose life is covered.
  @TC-POL-001
  Scenario: Issue term life policy with primary life assured only
    Given policy applicant "Rajesh Kumar" passes underwriting with age 35 and sum assured 5000000 INR
    When a policy is issued with product "TERM20" and primary insured "Rajesh Kumar"
    And no secondary insured is attached
    Then the policy status should be "In Force"
    And the primary insured role should be "Life Assured"
    And the secondary insured indicator should be "Not Present"
    And base cover sum assured should be 5000000 INR

  @TC-POL-002
  Scenario: Issue joint life policy with primary and secondary life assured
    Given primary insured "Rajesh Kumar" age 35 and secondary insured "Priya Kumar" age 33 are both insurable
    When a policy is issued with product "TERM20" and joint life structure "Primary + Secondary"
    Then the policy should list primary insured "Rajesh Kumar" and secondary insured "Priya Kumar"
    And the secondary insured relationship should be "Spouse"
    And both insureds should have unique customer IDs linked to the same policy number

  @TC-POL-003
  Scenario: Secondary insured cannot be same person as primary
    Given primary insured "Rajesh Kumar" is on the application
    When underwriting attempts to attach secondary insured "Rajesh Kumar" with relationship "Spouse"
    Then issuance should be rejected with reason containing "Secondary insured must be a different person"

  @TC-POL-004
  Scenario: Secondary insured age above product maximum blocks issuance
    Given primary insured "Rajesh Kumar" age 40 is insurable
    And secondary insured "Senior Parent" age 72 exceeds product maximum age 65 for secondary life
    When issuance is submitted for joint life policy
    Then underwriting decision should be "Decline"
    And decline reason should contain "Secondary life age"

  @negative @TC-POL-005
  Scenario: Policy in lapsed status blocks new rider attachment
    Given an in-force policy exists for primary insured "Rajesh Kumar"
    And the policy lapses due to unpaid premium beyond grace period
    When servicing requests rider attachment "Critical Illness (CI)"
    Then servicing should reject with reason containing "Policy not in force"

  @regression @TC-POL-006
  Scenario: Endorsement adds secondary insured mid-term when product allows
    Given an in-force policy exists with only primary insured "Rajesh Kumar"
    And product rules allow secondary life addition within first policy year
    When endorsement "Add Secondary Life" is processed for spouse "Priya Kumar"
    Then endorsement status should be "Completed"
    And secondary insured "Priya Kumar" should appear on policy with effective date today
    And prior claims history should remain unchanged