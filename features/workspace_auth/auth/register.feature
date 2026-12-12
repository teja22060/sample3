@smoke @selenium @regression
Feature: Create account
  New users register at /register with email, password, and optional workspace name.
  Creator becomes admin of a new workspace with a join code.

  Background:
    Given the API and UI are available

  @TC-AUTH-010
  Scenario: User registers with a new email and workspace name
    Given I am on "/register" with no active session
    And I have a unique test email saved as "newUserEmail"
    When I enter "QA Tester" in the "Full name" field
    And I enter the stored email in the "Email" field
    And I enter "Test@1234" in the "Password" field
    And I enter "QA Workspace" in the "Workspace name (optional)" field
    And I click the "Create account" button
    Then the browser URL should be "/dashboard"
    And I should see the heading "Dashboard"
    And the sidebar should show workspace name "QA Workspace"
    And the header should show role badge "admin"
    And the navigation link "Users" should be visible
    And local storage should contain key "wa_token" with a non-empty value

  @regression @TC-AUTH-011
  Scenario: User registers without optional workspace uses default workspace name
    Given I am on "/register" with no active session
    And I have a unique test email saved as "newUserEmail"
    When I enter "Solo QA" in the "Full name" field
    And I enter the stored email in the "Email" field
    And I enter "Test@1234" in the "Password" field
    And I click the "Create account" button
    Then the browser URL should be "/dashboard"
    And the header should show role badge "admin"

  @TC-AUTH-012
  Scenario: Duplicate email shows registration error
    Given I am on "/register" with no active session
    When I enter "Existing User" in the "Full name" field
    And I enter "admin@example.com" in the "Email" field
    And I enter "Test@1234" in the "Password" field
    And I click the "Create account" button
    Then the browser URL should be "/register"
    And I should see an error message containing "already registered"

  @regression @TC-AUTH-013
  Scenario: Register page links to sign in
    Given I am on "/register" with no active session
    When I follow the link "Sign in"
    Then the browser URL should be "/login"
    And I should see the heading "Sign in"

  @regression @TC-AUTH-014
  Scenario: Password shorter than eight characters is rejected
    Given I am on "/register" with no active session
    And I have a unique test email saved as "newUserEmail"
    When I enter "Short Pwd" in the "Full name" field
    And I enter the stored email in the "Email" field
    And I enter "short" in the "Password" field
    And I click the "Create account" button
    Then the browser URL should be "/register"
    And local storage should not contain key "wa_token"