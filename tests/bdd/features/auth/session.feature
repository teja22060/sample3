@smoke @regression
Feature: Session
  Logout clears the session

  Scenario: Admin can logout
    Given the application UI is available
    When I log in as admin
    And I log out from the profile menu
    Then I should see the login page