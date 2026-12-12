@smoke @selenium @regression
Feature: Create new workspace (Quick create)
  Any signed-in user can create a workspace from the sidebar Quick create control.
  Creator becomes admin of the new workspace.

  Background:
    Given the API and UI are available
    And the database is seeded with workspace "Acme Inc"

  @admin @TC-WS-100
  Scenario: Admin creates a new workspace from quick create
    Given I am logged in as "admin@example.com" with password "Test@1234"
    When I open "/dashboard"
    And I enter "Ops Hub" in the quick create workspace field
    And I click the create workspace button
    Then the sidebar should show workspace name "Ops Hub"
    And the header should show role badge "admin"
    And the browser URL should be "/dashboard"

  @member @TC-WS-101
  Scenario: Member creates a new workspace from quick create
    Given I am logged in as "user@example.com" with password "Test@1234"
    When I open "/dashboard"
    And I enter "Member Lab" in the quick create workspace field
    And I click the create workspace button
    Then the sidebar should show workspace name "Member Lab"
    And the header should show role badge "admin"
    And the navigation link "Users" should be visible

  @regression @TC-WS-102
  Scenario: Quick create with empty name does not switch workspace
    Given I am logged in as "admin@example.com" with password "Test@1234"
    When I open "/dashboard"
    And I click the create workspace button
    Then the sidebar should show workspace name "Acme Inc"

  @regression @TC-WS-103
  Scenario: Workspace switcher lists Acme Inc after creating another workspace
    Given I am logged in as "admin@example.com" with password "Test@1234"
    When I open "/dashboard"
    And I enter "Second WS" in the quick create workspace field
    And I click the create workspace button
    Then the workspace switcher should include "Acme Inc" and "Second WS"