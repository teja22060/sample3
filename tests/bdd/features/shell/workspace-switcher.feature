@regression
Feature: Workspace switcher
  Users can create and join workspaces

  Scenario: Admin creates a workspace
    Given the application UI is available
    When I log in as admin
    And I create workspace "E2E Temp Workspace"
    Then I should be on the dashboard page

  Scenario: Invalid join code shows error
    When I log in as member
    And I attempt to join workspace with code "ZZZZZZZZ"
    Then I should see workspace shell error