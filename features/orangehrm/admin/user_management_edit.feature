@orangehrm @selenium @regression
Feature: Admin edit system user
  Edit User allows changing role and status for an existing account.

  Background:
    Given OrangeHRM demo application is available
    And I am logged into OrangeHRM as demo admin
    When I open OrangeHRM path "/web/index.php/admin/viewSystemUsers"

  @TC-ORH-UM-030
  Scenario: Edit Admin user opens edit form with current values
    When I click edit on the OrangeHRM users table row for "Admin"
    Then the browser URL should contain "/admin/saveSystemUser/"
    And I should see the OrangeHRM section heading "Edit User"
    And the OrangeHRM "Username" field on the user form should contain "Admin"
    And the OrangeHRM "User Role" field on the user form should show "Admin"
    And the OrangeHRM "Employee Name" field on the user form should not be empty

  @TC-ORH-UM-031
  Scenario: User Role dropdown on edit offers Admin and ESS
    When I click edit on the OrangeHRM users table row for "Admin"
    And I open the OrangeHRM "User Role" field dropdown on the user form
    Then the OrangeHRM dropdown should include option "Admin"
    And the OrangeHRM dropdown should include option "ESS"

  @TC-ORH-UM-032
  Scenario: Cancel on edit returns to list without URL save
    When I click edit on the OrangeHRM users table row for "Admin"
    And I click the OrangeHRM "Cancel" button
    Then the browser URL should contain "/admin/viewSystemUsers"
    And the OrangeHRM users table should contain username "Admin"