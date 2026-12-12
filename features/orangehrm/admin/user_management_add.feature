@orangehrm @selenium @regression @mutating
Feature: Admin add system user
  The Add User form collects role, employee, status, username, and password.

  Background:
    Given OrangeHRM demo application is available
    And I am logged into OrangeHRM as demo admin
    When I open OrangeHRM path "/web/index.php/admin/viewSystemUsers"

  @TC-ORH-UM-020
  Scenario: Add opens the add user form
    When I click the OrangeHRM "Add" button
    Then the browser URL should contain "/admin/saveSystemUser"
    And I should see the OrangeHRM section heading "Add User"
    And I should see the OrangeHRM field label "User Role"
    And I should see the OrangeHRM field label "Employee Name"
    And I should see the OrangeHRM field label "Status"
    And I should see the OrangeHRM field label "Username"
    And I should see the OrangeHRM field label "Password"
    And I should see the OrangeHRM field label "Confirm Password"
    And I should see the OrangeHRM button "Cancel"
    And I should see the OrangeHRM button "Save"

  @TC-ORH-UM-021
  Scenario: Add user form shows password strength guidance
    When I click the OrangeHRM "Add" button
    Then I should see OrangeHRM text containing "strong password"

  @TC-ORH-UM-022
  Scenario: Save without required fields shows validation
    When I click the OrangeHRM "Add" button
    And I click the OrangeHRM "Save" button
    Then I should see OrangeHRM required field validation for "User Role"
    And I should see OrangeHRM required field validation for "Status"
    And I should see OrangeHRM required field validation for "Username"
    And I should see OrangeHRM required field validation for "Password"

  @TC-ORH-UM-023
  Scenario: Cancel returns to system users list
    When I click the OrangeHRM "Add" button
    And I click the OrangeHRM "Cancel" button
    Then the browser URL should contain "/admin/viewSystemUsers"
    And I should see the OrangeHRM section heading "System Users"

  @TC-ORH-UM-024 @mutating
  Scenario: Create ESS user with unique username
    When I click the OrangeHRM "Add" button
    And I select "ESS" in the OrangeHRM "User Role" field on the user form
    And I select "Enabled" in the OrangeHRM "Status" field on the user form
    And I pick the first OrangeHRM employee name hint for "a"
    And I enter a unique OrangeHRM username with prefix "auto_ess_"
    And I enter "AutoTest@1234" in the OrangeHRM "Password" field on the user form
    And I enter "AutoTest@1234" in the OrangeHRM "Confirm Password" field
    And I click the OrangeHRM "Save" button
    Then the browser URL should contain "/admin/viewSystemUsers"
    And the OrangeHRM users table should contain the generated OrangeHRM username