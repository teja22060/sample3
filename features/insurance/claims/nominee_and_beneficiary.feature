@insurance @claims @policy @regression
Feature: Nominee and beneficiary rules on claims
  Nominee = person named on policy to receive claim money. Appointee = adult who receives payout for a minor nominee.
  Beneficiary = payee for a specific benefit (may differ from base nominee on joint life).
  DOD = Date of Death (rules frozen as of this date). Succession certificate = legal heir document when no nominee.
  See GLOSSARY.md.

  Background:
    Given the insurance core policy system is available
    And claims management system is available

  @TC-CLM-050
  Scenario: Death claim paid to registered nominee when no succession certificate required
    Given policy "POL-40001" has nominee "Priya Kumar" age 40 with share 100 percent
    When death claim is approved for primary life
    Then default payee should be "Priya Kumar"
    And legal heir workflow should not be triggered

  @TC-CLM-051 @negative
  Scenario: Minor nominee requires appointee account for payout
    Given nominee "Child Kumar" age 12 with appointee not registered
    When assessor attempts payout release
    Then payout should be blocked with reason containing "Appointee required for minor nominee"

  @TC-CLM-052
  Scenario: Nominee change after death date is ignored for claim settlement
    Given date of death is "2025-02-01"
    And nominee change to "Other Person" is recorded effective "2025-02-15"
    When claim settlement uses nominee rules as of date of death
    Then payee should remain nominee active on "2025-02-01"
    And payee should not be "Other Person"

  @negative @TC-CLM-053
  Scenario: Nominee share not totaling 100 percent blocks claim approval
    Given nominees "A" 60 percent and "B" 30 percent on policy
    When assessor attempts approval
    Then approval should be blocked with error containing "Nominee shares must total 100"

  @TC-CLM-054
  Scenario: Secondary insured death pays per joint life schedule not primary nominee only
    Given joint life policy names primary nominee for primary death only in schedule
    And secondary life has separate beneficiary "Spouse Parents Fund" for secondary death
    When FNOL is for death of secondary insured
    Then default payee should be "Spouse Parents Fund"
    And primary nominee should not receive secondary life benefit