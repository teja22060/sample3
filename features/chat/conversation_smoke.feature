Feature: Chat conversations
  Smoke covers create/list only — no live OpenAI in CI.

  @smoke @chat @api
  Scenario: Admin creates a conversation via API
    Given API client authenticated as admin for "Acme Inc"
    When I create a chat conversation with engine "openai"
    Then the API response status should be 201

  @smoke @chat @ui
  Scenario: Admin opens chat UI shell
    Given I am signed in as admin on the UI
    When I open the chat page in the browser
    Then I should see the new chat button