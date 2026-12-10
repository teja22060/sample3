@regression @admin
Feature: Workspace join code
  Admins manage invite codes

  Scenario: Admin sees join code on workspace page
    Given the application UI is available
    When I log in as admin
    And I open nav link "Workspace"
    Then I should see workspace page heading
    And I should see join code field
    And I should see button "Copy"