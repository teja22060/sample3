@smoke @selenium
Feature: Logout
  Authenticated users sign out from the profile menu.
  Session tokens are cleared and protected routes require login again.

  Background:
    Given the API and UI are available
    And the database is seeded with workspace "Acme Inc"

  @TC-AUTH-020
  # TC-AUTH-020 | P0 | Positive — Logout
  Scenario: Admin logs out from profile menu
    Given I am logged in as "admin@example.com" with password "Test@1234"
    When I open the profile menu
    And I click the "Logout" menu item
    Then the browser URL should be "/login"
    And I should see the heading "Sign in"
    And local storage should not contain key "wa_token"

  @TC-AUTH-021
  # TC-AUTH-021 | P1 | Negative — Protected route after logout
  Scenario: Dashboard requires login after logout
    Given I am logged in as "admin@example.com" with password "Test@1234"
    When I open the profile menu
    And I click the "Logout" menu item
    And I navigate to "/dashboard"
    Then the browser URL should be "/login"