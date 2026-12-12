@smoke @selenium
Feature: Role-based navigation
  Sidebar links reflect workspace role (admin vs member).

  Background:
    Given the API and UI are available
    And the database is seeded with workspace "Acme Inc"

  @admin @TC-RBAC-001
  Scenario: Admin sees full application navigation
    Given I am logged in as "admin@example.com" with password "Test@1234"
    When I open "/dashboard"
    Then the navigation link "Dashboard" should be visible
    And the navigation link "Chat · OpenAI" should be visible
    And the navigation link "Chat · LangGraph" should be visible
    And the navigation link "Users" should be visible
    And the navigation link "Workspace" should be visible

  @member @TC-RBAC-002
  Scenario: Member sees chat and dashboard without admin links
    Given I am logged in as "user@example.com" with password "Test@1234"
    When I open "/dashboard"
    Then the navigation link "Dashboard" should be visible
    And the navigation link "Chat · OpenAI" should be visible
    And the navigation link "Chat · LangGraph" should be visible
    And the navigation link "Users" should not be visible
    And the navigation link "Workspace" should not be visible

  @member @TC-RBAC-003
  Scenario: Member opening workspace admin route is redirected
    Given I am logged in as "user@example.com" with password "Test@1234"
    When I open "/workspace"
    Then the browser URL should be "/dashboard"

  @member @TC-RBAC-004
  Scenario: Member opening users admin route is redirected
    Given I am logged in as "user@example.com" with password "Test@1234"
    When I open "/users"
    Then the browser URL should be "/dashboard"