@orangehrm @selenium @smoke @regression
Feature: OrangeHRM header user menu
  The profile dropdown exposes account and session actions.

  Background:
    Given OrangeHRM demo application is available
    And I am logged into OrangeHRM as demo admin
    When I open OrangeHRM path "/web/index.php/dashboard/index"

  @TC-ORH-PROF-001
  Scenario: Profile menu lists account actions
    When I open the OrangeHRM header profile menu
    Then the OrangeHRM profile menu should include "About"
    And the OrangeHRM profile menu should include "Support"
    And the OrangeHRM profile menu should include "Change Password"
    And the OrangeHRM profile menu should include "Logout"

  @TC-ORH-PROF-002
  Scenario: Logout returns to login page
    When I open the OrangeHRM header profile menu
    And I click the OrangeHRM profile menu item "Logout"
    Then the browser URL should contain "/auth/login"
    And I should see the OrangeHRM login heading "Login"