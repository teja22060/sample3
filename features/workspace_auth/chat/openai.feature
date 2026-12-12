@smoke @selenium @chat
Feature: Chat — OpenAI SDK engine
  Workspace-scoped conversations on /chat with streaming replies and MCP tools.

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
    When I send chat message "What is the weather in Bangalore today? Use web search if needed."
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

  @member @TC-CHAT-003
  Scenario: Member can open OpenAI chat and send a message
    Given I am logged in as "user@example.com" with password "Test@1234"
    When I open "/chat"
    Then I should see chat engine tab "OpenAI SDK" selected
    And I click the "New chat" button
    When I send chat message "What is the weather in Bangalore?"
    Then the chat should show an assistant reply with non-empty text

  @regression @admin @TC-CHAT-004
  Scenario: Chat page shows suggestion chips before first message
    Given I am logged in as "admin@example.com" with password "Test@1234"
    When I open "/chat"
    And I click the "New chat" button
    Then I should see page text "How can I help?"