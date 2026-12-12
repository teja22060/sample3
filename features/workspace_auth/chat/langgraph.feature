@smoke @selenium @chat
Feature: Chat — LangGraph engine
  Separate conversation list on /langgraph with engine toggle.

  Background:
    Given the API and UI are available
    And the database is seeded with workspace "Acme Inc"
    And OpenAI is configured on the server

  @admin @TC-CHAT-010
  Scenario: Admin uses LangGraph chat engine
    Given I am logged in as "admin@example.com" with password "Test@1234"
    When I open "/langgraph"
    Then I should see chat engine tab "LangGraph" selected
    And I click the "New chat" button
    When I send chat message "What is the weather in Bangalore today?"
    Then the chat should show an assistant reply with non-empty text
    And chat streaming should be complete

  @admin @TC-CHAT-011
  Scenario: Engine tabs switch between OpenAI and LangGraph routes
    Given I am logged in as "admin@example.com" with password "Test@1234"
    When I open "/chat"
    And I click the chat engine tab "LangGraph"
    Then the browser URL should be "/langgraph"
    When I click the chat engine tab "OpenAI SDK"
    Then the browser URL should be "/chat"

  @member @TC-CHAT-012
  Scenario: Member can use LangGraph chat
    Given I am logged in as "user@example.com" with password "Test@1234"
    When I open "/langgraph"
    Then I should see chat engine tab "LangGraph" selected
    And I click the "New chat" button
    When I send chat message "What is the weather in Bangalore?"
    Then the chat should show an assistant reply with non-empty text