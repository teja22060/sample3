@smoke @selenium
Feature: Workspace join code settings (admin page)
  Admins view, copy, and regenerate join code at /workspace.
  Members are redirected when opening /workspace.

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

  @regression @admin @TC-WS-012
  Scenario: Admin can regenerate join code
    Given I am logged in as "admin@example.com" with password "Test@1234"
    When I open "/workspace"
    And I capture the workspace join code value
    And I click the "Regenerate join code" button
    Then the workspace join code value should differ from captured

  @member @TC-WS-013
  Scenario: Member is redirected from workspace settings URL
    Given I am logged in as "user@example.com" with password "Test@1234"
    When I open "/workspace"
    Then the browser URL should be "/dashboard"
    And the navigation link "Workspace" should not be visible