@smoke @regression
Feature: Dashboard
  Workspace statistics overview

  Scenario: Admin sees dashboard stats
    Given the application UI is available
    When I log in as admin
    Then I should see dashboard heading
    And I should see stat card "Total members"

  Scenario: Member sees dashboard stats
    When I log in as member
    Then I should see dashboard heading
    And I should see stat card "Total members"