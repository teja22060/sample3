@smoke @selenium
Feature: Sign in
  Workspace users authenticate with email and password.
  Successful login stores a JWT and lands on the dashboard for the active workspace.
  Routes: /login → /dashboard

  Background:
    Given the API and UI are available
    And the database is seeded with workspace "Acme Inc"

  @admin @TC-AUTH-001
  # TC-AUTH-001 | P0 | Positive — Admin valid login
  Scenario: Admin signs in with valid credentials
    Given I am on "/login" with no active session
    When I enter "admin@example.com" in the "Email" field
    And I enter "Test@1234" in the "Password" field
    And I click the "Sign in" button
    Then the browser URL should be "/dashboard"
    And I should see the heading "Dashboard"
    And the sidebar should show workspace name "Acme Inc"
    And the navigation link "Users" should be visible
    And the navigation link "Workspace" should be visible
    And local storage should contain key "wa_token" with a non-empty value

  @member @TC-AUTH-002
  # TC-AUTH-002 | P0 | Positive — Member valid login
  Scenario: Member signs in with valid credentials
    Given I am on "/login" with no active session
    When I enter "user@example.com" in the "Email" field
    And I enter "Test@1234" in the "Password" field
    And I click the "Sign in" button
    Then the browser URL should be "/dashboard"
    And I should see the heading "Dashboard"
    And the navigation link "Users" should not be visible
    And the navigation link "Workspace" should not be visible

  @TC-AUTH-003
  # TC-AUTH-003 | P0 | Negative — Invalid password
  Scenario: Invalid password shows error and stays on login
    Given I am on "/login" with no active session
    When I enter "admin@example.com" in the "Email" field
    And I enter "wrong-password" in the "Password" field
    And I click the "Sign in" button
    Then the browser URL should be "/login"
    And I should see an error message containing "Unauthorized"
    And local storage should not contain key "wa_token"

  @TC-AUTH-004
  # TC-AUTH-004 | P2 | Positive — Link to register
  Scenario: Sign in page links to create account
    Given I am on "/login" with no active session
    When I follow the link "Create one"
    Then the browser URL should be "/register"
    And I should see the heading "Create account"