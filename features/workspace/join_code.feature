@smoke @selenium
Feature: Workspace join code settings
  Admins view, copy, and regenerate the workspace join code.
  Members cannot access the Workspace settings page.
  Route: /workspace (admin only)

  Background:
    Given the API and UI are available
    And the database is seeded with workspace "Acme Inc"

  @admin @TC-WS-010
  Scenario: Admin sees join code on workspace page
    Given I am logged in as "admin@example.com" with password "Test@1234"
    When I open "/workspace"
    Then I should see the heading "Workspace"
    And I should see the join code input with a value length at least 4
    And I should see the button "Copy"
    And I should see the button "Regenerate join code"

  @admin @TC-WS-011
  Scenario: Admin can copy join code
    Given I am logged in as "admin@example.com" with password "Test@1234"
    When I open "/workspace"
    And I click the "Copy" button
    Then I should see the button "Copied"

  @member @TC-WS-012
  Scenario: Member is redirected from workspace settings URL
    Given I am logged in as "user@example.com" with password "Test@1234"
    When I open "/workspace"
    Then the browser URL should be "/dashboard"