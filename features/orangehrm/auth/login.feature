@orangehrm @selenium @smoke @regression
Feature: OrangeHRM login
  Users sign in at /web/index.php/auth/login.
  The login page displays demo credentials: Username Admin, Password admin123.

  Background:
    Given OrangeHRM demo application is available
    And I am on the OrangeHRM login page with no active session

  @TC-ORH-AUTH-001
  Scenario: Login page shows demo credential hint
    Then I should see the OrangeHRM login heading "Login"
    And the login page should show demo hint "Username : Admin"
    And the login page should show demo hint "Password : admin123"
    And I should see the OrangeHRM "Login" submit button

  @TC-ORH-AUTH-002
  Scenario: Admin signs in with valid demo credentials
    When I enter "Admin" in the OrangeHRM username field
    And I enter "admin123" in the OrangeHRM password field
    And I click the OrangeHRM "Login" button
    Then the browser URL should contain "/dashboard/index"
    And I should see the OrangeHRM page heading "Dashboard"
    And the OrangeHRM header should show logged-in user name

  @TC-ORH-AUTH-003
  Scenario: Invalid password shows error and stays on login
    When I enter "Admin" in the OrangeHRM username field
    And I enter "wrong-password" in the OrangeHRM password field
    And I click the OrangeHRM "Login" button
    Then the browser URL should contain "/auth/login"
    And I should see an OrangeHRM login error message
    And I should see the OrangeHRM login heading "Login"

  @TC-ORH-AUTH-004
  Scenario: Empty username blocks login
    When I enter "admin123" in the OrangeHRM password field
    And I click the OrangeHRM "Login" button
    Then the browser URL should contain "/auth/login"
    And I should see a required field validation on the OrangeHRM username field

  @TC-ORH-AUTH-005
  Scenario: Empty password blocks login
    When I enter "Admin" in the OrangeHRM username field
    And I click the OrangeHRM "Login" button
    Then the browser URL should contain "/auth/login"
    And I should see a required field validation on the OrangeHRM password field

  @TC-ORH-AUTH-006
  Scenario: Forgot password link is visible
    Then I should see the OrangeHRM link "Forgot your password?"
    And the OrangeHRM footer should show version text "OrangeHRM OS"