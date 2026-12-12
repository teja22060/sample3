@smoke @selenium
Feature: Dashboard statistics
  Overview of workspace membership at /dashboard for admin and member.

  Background:
    Given the API and UI are available
    And the database is seeded with workspace "Acme Inc"

  @admin @TC-DASH-001
  Scenario: Admin sees stat cards and recent members
    Given I am logged in as "admin@example.com" with password "Test@1234"
    When I open "/dashboard"
    Then I should see the heading "Dashboard"
    And I should see the stat card "Total members"
    And I should see the stat card "Admins"
    And I should see the stat card "Members"
    And I should see the stat card "My workspaces"
    And I should see the table section "Recent members"
    And the stat card "Total members" should show a value greater than "0"
    And I should see table cell containing "user@example.com"
    And I should see table cell containing "admin@example.com"

  @member @TC-DASH-002
  Scenario: Member sees the same dashboard overview without admin nav
    Given I am logged in as "user@example.com" with password "Test@1234"
    When I open "/dashboard"
    Then I should see the heading "Dashboard"
    And I should see the stat card "Total members"
    And I should see the table section "Recent members"
    And the navigation link "Users" should not be visible

  @regression @TC-DASH-003
  Scenario: Dashboard shows membership mix section for admin
    Given I am logged in as "admin@example.com" with password "Test@1234"
    When I open "/dashboard"
    Then I should see page text "Membership mix"

  @regression @TC-DASH-004
  Scenario: Recent members table shows role column
    Given I am logged in as "admin@example.com" with password "Test@1234"
    When I open "/dashboard"
    Then I should see the table column "Role"
    And I should see table cell containing "member"
    And I should see table cell containing "admin"