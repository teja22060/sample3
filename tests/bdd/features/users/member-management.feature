@regression @admin
Feature: Users management
  Admins manage workspace members

  Scenario: Admin views members table
    Given the application UI is available
    When I log in as admin
    And I open nav link "Users"
    Then I should see users page heading
    And I should see members table