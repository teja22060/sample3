@smoke @selenium @regression
Feature: Workspace members (Users page)
  Admins manage member roles and removals on the Users page.
  Route: /users (admin only)

  Background:
    Given the API and UI are available
    And the database is seeded with workspace "Acme Inc"

  @admin @TC-USR-001
  Scenario: Admin sees members table with seeded users
    Given I am logged in as "admin@example.com" with password "Test@1234"
    When I open "/users"
    Then I should see the heading "Users"
    And I should see the table column "Name"
    And I should see the table column "Email"
    And I should see the table column "Role"
    And I should see table cell containing "user@example.com"

  @admin @TC-USR-002
  Scenario: Admin sees Make admin for member role row
    Given I am logged in as "admin@example.com" with password "Test@1234"
    When I open "/users"
    Then I should see the button "Make admin" for member "user@example.com"

  @member @TC-USR-003
  Scenario: Member cannot open Users page via URL
    Given I am logged in as "user@example.com" with password "Test@1234"
    When I open "/users"
    Then the browser URL should be "/dashboard"