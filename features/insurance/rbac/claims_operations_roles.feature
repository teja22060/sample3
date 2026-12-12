@insurance @claims @rbac
Feature: Claims operations — role-based access (RBAC)
  RBAC = Role-Based Access Control. CSR = Customer Service Representative (FNOL intake).
  FNOL = First Notice of Loss. NEFT payout = executed by Finance/Payout Operations after approval.
  Claims Assessor = investigates and approves within financial authority limit.
  See GLOSSARY.md.

  Background:
    Given the claims management system is available
    And user accounts for roles are provisioned

  @TC-RBAC-INS-001
  Scenario: Customer Service Representative (CSR) can register First Notice of Loss (FNOL) but cannot approve
    Given user "csr_anusha" is logged in with role "Customer Service"
    When user submits First Notice of Loss (FNOL) for valid policy
    Then FNOL submission should succeed
    When user attempts to set claim decision "Approved"
    Then action should be denied with error containing "Insufficient privilege"

  @TC-RBAC-INS-002
  Scenario: Claims assessor can approve claims within authority limit
    Given user "assessor_1" has approval limit 2000000 INR
    And claim net payable is 1500000 INR
    When assessor submits approval
    Then claim decision should be "Approved"

  @negative @TC-RBAC-INS-003
  Scenario: Claims assessor cannot approve above authority limit
    Given user "assessor_1" has approval limit 2000000 INR
    And claim net payable is 5000000 INR
    When assessor submits approval
    Then action should require escalation to role "Claims Supervisor"

  @TC-RBAC-INS-004
  Scenario: Medical officer can edit medical opinion not financial decision
    Given user "medical_reviewer" has role "Medical Officer"
    When user records medical opinion "Cause consistent with certificate"
    Then medical opinion should be saved
    When user attempts to edit payout amount
    Then action should be denied

  @TC-RBAC-INS-005
  Scenario: Finance payout ops cannot change claim liability decision
    Given user "finance_ops" has role "Payout Operations"
    When user executes NEFT batch
    Then payment should proceed for approved claims
    When user attempts repudiation
    Then action should be denied

  @TC-RBAC-INS-006
  Scenario: Supervisor can override assessor within audit trail
    Given claim is escalated for high value
    And user "supervisor_1" has role "Claims Supervisor"
    When supervisor approves with override reason "Committee decision documented"
    Then audit log should contain override reason and supervisor ID