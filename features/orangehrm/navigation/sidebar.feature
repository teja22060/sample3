@orangehrm @selenium @regression
Feature: OrangeHRM sidebar navigation
  The left sidebar exposes main modules; Admin leads to user management.

  Background:
    Given OrangeHRM demo application is available
    And I am logged into OrangeHRM as demo admin

  @TC-ORH-NAV-001
  Scenario: Sidebar lists main modules
    When I open OrangeHRM path "/web/index.php/dashboard/index"
    Then the OrangeHRM sidebar should include "Search"
    And the OrangeHRM sidebar should include "Admin"
    And the OrangeHRM sidebar should include "PIM"
    And the OrangeHRM sidebar should include "Leave"
    And the OrangeHRM sidebar should include "Time"
    And the OrangeHRM sidebar should include "Recruitment"
    And the OrangeHRM sidebar should include "My Info"
    And the OrangeHRM sidebar should include "Performance"
    And the OrangeHRM sidebar should include "Dashboard"
    And the OrangeHRM sidebar should include "Directory"
    And the OrangeHRM sidebar should include "Maintenance"
    And the OrangeHRM sidebar should include "Claim"
    And the OrangeHRM sidebar should include "Buzz"

  @TC-ORH-NAV-002
  Scenario: Open Admin user management from sidebar
    When I open OrangeHRM path "/web/index.php/dashboard/index"
    And I click the OrangeHRM sidebar item "Admin"
    Then the browser URL should contain "/admin/viewSystemUsers"
    And I should see the OrangeHRM breadcrumb "Admin / User Management"

  @TC-ORH-NAV-003
  Scenario: Admin sub-navigation tabs are visible on user management
    When I open OrangeHRM path "/web/index.php/admin/viewSystemUsers"
    Then the OrangeHRM admin menu should include "User Management"
    And the OrangeHRM admin menu should include "Job"
    And the OrangeHRM admin menu should include "Organization"
    And the OrangeHRM admin menu should include "Qualifications"
    And the OrangeHRM admin menu should include "Nationalities"
    And the OrangeHRM admin menu should include "Corporate Branding"
    And the OrangeHRM admin menu should include "Configuration"