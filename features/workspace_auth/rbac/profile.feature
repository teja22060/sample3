@regression @selenium
Feature: Profile menu
  Header profile menu shows signed-in identity and logout.

  Background:
    Given the API and UI are available
    And the database is seeded with workspace "Acme Inc"

  @admin @TC-RBAC-010
  Scenario: Admin profile menu shows email
    Given I am logged in as "admin@example.com" with password "Test@1234"
    When I open "/dashboard"
    And I open the profile menu
    Then I should see profile menu text containing "admin@example.com"
    And I should see the "Logout" menu item

  @member @TC-RBAC-011
  Scenario: Member profile menu shows email
    Given I am logged in as "user@example.com" with password "Test@1234"
    When I open "/chat"
    And I open the profile menu
    Then I should see profile menu text containing "user@example.com"