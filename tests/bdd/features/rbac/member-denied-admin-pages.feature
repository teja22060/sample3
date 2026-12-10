@smoke @regression @member
Feature: Member denied admin pages
  Members cannot access admin-only routes

  Scenario: Member visiting Users is redirected
    Given the application UI is available
    When I log in as member
    And I open path "/users"
    Then I should be on the dashboard page

  Scenario: Member visiting Workspace is redirected
    When I log in as member
    And I open path "/workspace"
    Then I should be on the dashboard page