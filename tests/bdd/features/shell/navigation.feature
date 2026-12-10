@smoke @regression
Feature: Sidebar navigation
  Navigation reflects workspace role

  Scenario: Admin sees all nav links
    Given the application UI is available
    When I log in as admin
    Then I should see nav link "Dashboard"
    And I should see nav link "Chat · OpenAI"
    And I should see nav link "Chat · LangGraph"
    And I should see nav link "Users"
    And I should see nav link "Workspace"

  Scenario: Member does not see admin nav links
    Given the application UI is available
    When I log in as member
    Then I should see nav link "Dashboard"
    And I should not see nav link "Users"
    And I should not see nav link "Workspace"