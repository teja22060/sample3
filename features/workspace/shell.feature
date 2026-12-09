@smoke @selenium @regression
Feature: Workspace sidebar shell
  Users switch workspaces, create new workspaces, and join with a code from the sidebar.

  Background:
    Given the API and UI are available
    And the database is seeded with workspace "Acme Inc"

  @admin @TC-WS-001
  Scenario: Workspace switcher shows Acme Inc for seeded admin
    Given I am logged in as "admin@example.com" with password "Test@1234"
    When I open "/dashboard"
    Then the sidebar should show workspace name "Acme Inc"
    And the header should show role badge "admin"

  @admin @TC-WS-002
  Scenario: Sidebar shows join workspace control
    Given I am logged in as "admin@example.com" with password "Test@1234"
    When I open "/dashboard"
    Then I should see the button "Join workspace"
    And I should see the field label "Join with code"