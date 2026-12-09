@smoke @selenium
Feature: Dashboard statistics
  The dashboard shows workspace membership metrics and recent joins.
  Route: /dashboard (member and admin)

  Background:
    Given the API and UI are available
    And the database is seeded with workspace "Acme Inc"

  @admin @TC-DASH-001
  Scenario: Admin sees dashboard stat cards and recent members
    Given I am logged in as "admin@example.com" with password "Test@1234"
    When I open "/dashboard"
    Then I should see the heading "Dashboard"
    And I should see the stat card "Total members"
    And I should see the stat card "Admins"
    And I should see the stat card "Members"
    And I should see the stat card "My workspaces"
    And I should see the table section "Recent members"
    And the stat card "Total members" should show a value greater than "0"

  @member @TC-DASH-002
  Scenario: Member sees the same dashboard overview
    Given I am logged in as "user@example.com" with password "Test@1234"
    When I open "/dashboard"
    Then I should see the heading "Dashboard"
    And I should see the stat card "Total members"
    And I should see the table section "Recent members"