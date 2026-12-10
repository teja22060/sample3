@regression @chat
Feature: Chat conversation delete
  Users can delete conversations they can access

  Scenario: Admin deletes a conversation
    Given the application UI is available
    When I log in as admin
    And I open nav link "Chat · OpenAI"
    And I start a new chat
    And I delete the active conversation
    Then I should see chat empty state