@smoke @selenium @chat
Feature: Chat — OpenAI SDK engine
  Workspace-scoped conversations on /chat with streaming replies and MCP tools.
  Route: /chat

  Background:
    Given the API and UI are available
    And the database is seeded with workspace "Acme Inc"
    And OpenAI is configured on the server

  @admin @TC-CHAT-001
  Scenario: Admin starts OpenAI chat and receives a reply
    Given I am logged in as "admin@example.com" with password "Test@1234"
    When I open "/chat"
    Then I should see chat engine tab "OpenAI SDK" selected
    And I click the "New chat" button
    When I send chat message "Say hello in one word."
    Then the chat should show an assistant reply with non-empty text
    And chat streaming should be complete

  @admin @TC-CHAT-002
  Scenario: Time tool prompt shows tool activity when MCP is enabled
    Given I am logged in as "admin@example.com" with password "Test@1234"
    When I open "/chat"
    And I click the "New chat" button
    When I send chat message "What time is it in UTC? Use the time tool."
    Then the chat should show at least one tool badge
    And the chat should show an assistant reply with non-empty text
    And chat streaming should be complete