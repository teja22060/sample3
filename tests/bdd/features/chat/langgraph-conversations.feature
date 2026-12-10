@regression @chat
Feature: LangGraph chat conversations
  Manage conversations on the LangGraph route

  Scenario: Member creates a new LangGraph conversation
    Given the application UI is available
    When I log in as member
    And I open nav link "Chat · LangGraph"
    And I start a new chat
    Then I should see chat composer