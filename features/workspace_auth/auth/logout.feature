@smoke @selenium
Feature: Logout
  Authenticated users sign out from the profile menu; session token is cleared.

  Background:
    Given the API and UI are available
    And the database is seeded with workspace "Acme Inc"

  @admin @TC-AUTH-020
  Scenario: Admin logs out from profile menu
    Given I am logged in as "admin@example.com" with password "Test@1234"
    When I open the profile menu
    And I click the "Logout" menu item
    Then the browser URL should be "/login"
    And I should see the heading "Sign in"
    And local storage should not contain key "wa_token"

  @member @TC-AUTH-021
  Scenario: Member logs out from profile menu
    Given I am logged in as "user@example.com" with password "Test@1234"
    When I open the profile menu
    And I click the "Logout" menu item
    Then the browser URL should be "/login"
    And local storage should not contain key "wa_token"

  @regression @TC-AUTH-022
  Scenario: Dashboard requires login after logout
    Given I am logged in as "admin@example.com" with password "Test@1234"
    When I open the profile menu
    And I click the "Logout" menu item
    And I navigate to "/dashboard"
    Then the browser URL should be "/login"

  @regression @TC-AUTH-023
  Scenario: Chat route requires login after logout
    Given I am logged in as "user@example.com" with password "Test@1234"
    When I open the profile menu
    And I click the "Logout" menu item
    And I navigate to "/chat"
    Then the browser URL should be "/login"