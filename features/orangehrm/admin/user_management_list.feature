@orangehrm @selenium @smoke @regression
Feature: Admin system users list
  Admin → User Management shows searchable table of system users.

  Background:
    Given OrangeHRM demo application is available
    And I am logged into OrangeHRM as demo admin
    When I open OrangeHRM path "/web/index.php/admin/viewSystemUsers"

  @TC-ORH-UM-001
  Scenario: System users page shows filter panel and results table
    Then I should see the OrangeHRM section heading "System Users"
    And I should see the OrangeHRM field label "Username"
    And I should see the OrangeHRM field label "User Role"
    And I should see the OrangeHRM field label "Employee Name"
    And I should see the OrangeHRM field label "Status"
    And I should see the OrangeHRM button "Reset"
    And I should see the OrangeHRM button "Search"
    And I should see the OrangeHRM button "Add"
    And the OrangeHRM users table should have column "Username"
    And the OrangeHRM users table should have column "User Role"
    And the OrangeHRM users table should have column "Employee Name"
    And the OrangeHRM users table should have column "Status"
    And the OrangeHRM users table should have column "Actions"

  @TC-ORH-UM-002
  Scenario: Records found count is displayed
    Then the OrangeHRM users list should show a records found count

  @TC-ORH-UM-003
  Scenario: Seeded Admin user appears in the table
    Then the OrangeHRM users table should contain username "Admin"
    And the OrangeHRM users table row for "Admin" should show role "Admin"
    And the OrangeHRM users table row for "Admin" should show status "Enabled"

  @TC-ORH-UM-004
  Scenario: Each row exposes edit and delete actions
    Then the OrangeHRM users table row for "Admin" should show edit action
    And the OrangeHRM users table row for "Admin" should show delete action