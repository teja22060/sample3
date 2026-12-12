@regression @selenium @chat
Feature: Conversation management
  Users delete their conversations from the chat sidebar.

  Background:
    Given the API and UI are available
    And the database is seeded with workspace "Acme Inc"
    And OpenAI is configured on the server

  @admin @TC-CHAT-020
  Scenario: Admin deletes own conversation after creating one
    Given I am logged in as "admin@example.com" with password "Test@1234"
    When I open "/chat"
    And I click the "New chat" button
    When I send chat message "Test thread for delete"
    Then chat streaming should be complete
    When I delete the active conversation from the sidebar
    Then I should see chat empty state "No conversations yet."

  @member @TC-CHAT-021
  Scenario: Member deletes own conversation on LangGraph
    Given I am logged in as "user@example.com" with password "Test@1234"
    When I open "/langgraph"
    And I click the "New chat" button
    When I send chat message "Delete me"
    Then chat streaming should be complete
    When I delete the active conversation from the sidebar
    Then I should see chat empty state "No conversations yet."