@smoke @selenium @regression
Feature: Workspace sidebar shell
  Sidebar workspace switcher, quick create, and join controls on authenticated pages.

  Background:
    Given the API and UI are available
    And the database is seeded with workspace "Acme Inc"

  @admin @TC-WS-001
  Scenario: Workspace switcher shows Acme Inc for seeded admin
    Given I am logged in as "admin@example.com" with password "Test@1234"
    When I open "/dashboard"
    Then the sidebar should show workspace name "Acme Inc"
    And the header should show role badge "admin"

  @member @TC-WS-002
  Scenario: Member sees member badge on dashboard
    Given I am logged in as "user@example.com" with password "Test@1234"
    When I open "/dashboard"
    Then the sidebar should show workspace name "Acme Inc"
    And the header should show role badge "member"

  @admin @TC-WS-003
  Scenario: Sidebar shows join workspace controls on chat page
    Given I am logged in as "admin@example.com" with password "Test@1234"
    When I open "/chat"
    Then I should see the button "Join workspace"
    And I should see the field label "Join with code"
    And I should see the field label "Quick create"

  @member @TC-WS-004
  Scenario: Member sees join and quick create on LangGraph page
    Given I am logged in as "user@example.com" with password "Test@1234"
    When I open "/langgraph"
    Then I should see the button "Join workspace"
    And I should see the field label "Quick create"