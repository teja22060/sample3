@smoke @selenium @regression
Feature: Join workspace with code
  Users join an existing workspace from the sidebar Join with code form.
  Seeded workspace Acme Inc uses join code ACME2024 when available.

  Background:
    Given the API and UI are available
    And the database is seeded with workspace "Acme Inc"

  @admin @TC-WS-110
  Scenario: Admin already in workspace stays on dashboard when re-joining same code
    Given I am logged in as "admin@example.com" with password "Test@1234"
    And a join code for workspace "Acme Inc" is known
    When I open "/dashboard"
    And I enter the known join code in the join with code field
    And I click the "Join workspace" button
    Then the sidebar should show workspace name "Acme Inc"
    And the browser URL should be "/dashboard"

  @member @TC-WS-111
  Scenario: Member joins with valid join code without error
    Given I am logged in as "user@example.com" with password "Test@1234"
    And a join code for workspace "Acme Inc" is known
    When I open "/dashboard"
    And I enter the known join code in the join with code field
    And I click the "Join workspace" button
    Then the sidebar should show workspace name "Acme Inc"
    And the sidebar should not show error message "Invalid join code"

  @regression @admin @TC-WS-112
  Scenario: Admin sees error for unknown join code (manual UI example SEDFGS)
    Given I am logged in as "admin@example.com" with password "Test@1234"
    When I open "/dashboard"
    And I enter join code "SEDFGS" in the join with code field
    And I click the "Join workspace" button
    Then I should see sidebar error containing "Invalid join code"
    And the sidebar should show workspace name "Acme Inc"
    And the browser URL should be "/dashboard"

  @regression @member @TC-WS-113
  Scenario: Member sees error for unknown join code
    Given I am logged in as "user@example.com" with password "Test@1234"
    When I open "/dashboard"
    And I enter join code "INVALID99" in the join with code field
    And I click the "Join workspace" button
    Then I should see sidebar error containing "Invalid join code"
    And the sidebar should show workspace name "Acme Inc"
    And the browser URL should be "/dashboard"

  @regression @TC-WS-114
  Scenario: Join code entry is case insensitive
    Given I am logged in as "admin@example.com" with password "Test@1234"
    And a join code for workspace "Acme Inc" is known
    When I open "/dashboard"
    And I enter join code "acme2024" in the join with code field
    And I click the "Join workspace" button
    Then the sidebar should show workspace name "Acme Inc"
    And the sidebar should not show error message "Invalid join code"

  @regression @TC-WS-115
  Scenario: Empty join code does not submit or show API error
    Given I am logged in as "user@example.com" with password "Test@1234"
    When I open "/dashboard"
    And I click the "Join workspace" button
    Then the browser URL should be "/dashboard"
    And the sidebar should not show error message "Invalid join code"

  @regression @admin @TC-WS-116
  Scenario: Whitespace-only join code is ignored like empty input
    Given I am logged in as "admin@example.com" with password "Test@1234"
    When I open "/dashboard"
    And I enter join code "   " in the join with code field
    And I click the "Join workspace" button
    Then the browser URL should be "/dashboard"
    And the sidebar should show workspace name "Acme Inc"
    And the sidebar should not show error message "Invalid join code"

  @regression @member @TC-WS-117
  Scenario: Join code with special characters only is rejected
    Given I am logged in as "user@example.com" with password "Test@1234"
    When I open "/dashboard"
    And I enter join code "@@##!!" in the join with code field
    And I click the "Join workspace" button
    Then I should see sidebar error containing "Invalid join code"
    And the sidebar should show workspace name "Acme Inc"

  @regression @admin @TC-WS-118
  Scenario: Valid join succeeds after a previous invalid attempt
    Given I am logged in as "admin@example.com" with password "Test@1234"
    And a join code for workspace "Acme Inc" is known
    When I open "/dashboard"
    And I enter join code "SEDFGS" in the join with code field
    And I click the "Join workspace" button
    Then I should see sidebar error containing "Invalid join code"
    When I enter the known join code in the join with code field
    And I click the "Join workspace" button
    Then the sidebar should show workspace name "Acme Inc"
    And the sidebar should not show error message "Invalid join code"