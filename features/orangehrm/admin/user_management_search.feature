@orangehrm @selenium @regression
Feature: Admin system users search
  Filters narrow the system users table by username, role, employee name, and status.

  Background:
    Given OrangeHRM demo application is available
    And I am logged into OrangeHRM as demo admin
    When I open OrangeHRM path "/web/index.php/admin/viewSystemUsers"

  @TC-ORH-UM-010
  Scenario: Search by username Admin returns matching rows
    When I enter "Admin" in the OrangeHRM "Username" filter field
    And I click the OrangeHRM "Search" button
    Then the OrangeHRM users table should contain username "Admin"
    And the OrangeHRM users table should not contain username "ESSUser5643"

  @TC-ORH-UM-011
  Scenario: Search by user role ESS filters to ESS users
    When I select "ESS" in the OrangeHRM "User Role" filter
    And I click the OrangeHRM "Search" button
    Then every OrangeHRM users table row should have role "ESS"

  @TC-ORH-UM-012
  Scenario: Search by status Disabled shows only disabled users
    When I select "Disabled" in the OrangeHRM "Status" filter
    And I click the OrangeHRM "Search" button
    Then every OrangeHRM users table row should have status "Disabled"

  @TC-ORH-UM-013
  Scenario: Reset clears filters and restores full list
    Given I enter "Admin" in the OrangeHRM "Username" filter field
    And I click the OrangeHRM "Search" button
    When I click the OrangeHRM "Reset" button
    Then the OrangeHRM "Username" filter field should be empty
    And the OrangeHRM users list should show a records found count greater than 1

  @TC-ORH-UM-014
  Scenario: User Role filter offers Admin and ESS
    When I open the OrangeHRM "User Role" filter dropdown
    Then the OrangeHRM dropdown should include option "Admin"
    And the OrangeHRM dropdown should include option "ESS"