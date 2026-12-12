@orangehrm @selenium @smoke @regression
Feature: OrangeHRM dashboard
  After login, the dashboard shows time, actions, quick launch, and distribution widgets.

  Background:
    Given OrangeHRM demo application is available
    And I am logged into OrangeHRM as demo admin

  @TC-ORH-DASH-001
  Scenario: Dashboard loads with primary widgets
    When I open OrangeHRM path "/web/index.php/dashboard/index"
    Then I should see the OrangeHRM page heading "Dashboard"
    And I should see the OrangeHRM widget "Time at Work"
    And I should see the OrangeHRM widget "My Actions"
    And I should see the OrangeHRM widget "Quick Launch"
    And I should see the OrangeHRM widget "Buzz Latest Posts"
    And I should see the OrangeHRM widget "Employees on Leave Today"
    And I should see the OrangeHRM widget "Employee Distribution by Sub Unit"

  @TC-ORH-DASH-002
  Scenario: Dashboard shows upgrade affordance
    When I open OrangeHRM path "/web/index.php/dashboard/index"
    Then I should see the OrangeHRM button "Upgrade"

  @TC-ORH-DASH-003
  Scenario: Quick Launch shows leave and timesheet shortcuts
    When I open OrangeHRM path "/web/index.php/dashboard/index"
    Then I should see the OrangeHRM quick launch item "Assign Leave"
    And I should see the OrangeHRM quick launch item "Leave List"
    And I should see the OrangeHRM quick launch item "Timesheets"
    And I should see the OrangeHRM quick launch item "Apply Leave"
    And I should see the OrangeHRM quick launch item "My Leave"
    And I should see the OrangeHRM quick launch item "My Timesheet"