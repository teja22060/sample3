@regression @chat
Feature: OpenAI chat conversations
  Manage conversations on the OpenAI SDK route

  Scenario: Admin creates a new OpenAI conversation
    Given the application UI is available
    When I log in as admin
    And I open nav link "Chat · OpenAI"
    And I start a new chat
    Then I should see chat composer

  Scenario: Admin renames a conversation
    When I log in as admin
    And I open nav link "Chat · OpenAI"
    And I start a new chat
    And I rename the active conversation to "Renamed E2E"
    Then the conversation list should contain "Renamed E2E"

  @requires-openai
  Scenario: Admin sends a message and receives a reply
    When I log in as admin
    And I open nav link "Chat · OpenAI"
    And I start a new chat
    And I send chat message "Say hello in one word"
    Then I should see assistant reply in chat