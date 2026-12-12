@smoke @selenium
Feature: Sign in
  Workspace users authenticate with email and password at /login.
  Seeded users: admin@example.com and user@example.com (password Test@1234).
  Successful login stores wa_token and lands on /dashboard.

  Background:
    Given the API and UI are available
    And the database is seeded with workspace "Acme Inc"

  @admin @TC-AUTH-001
  Scenario: Admin signs in with valid credentials
    Given I am on "/login" with no active session
    When I enter "admin@example.com" in the "Email" field
    And I enter "Test@1234" in the "Password" field
    And I click the "Sign in" button
    Then the browser URL should be "/dashboard"
    And I should see the heading "Dashboard"
    And the sidebar should show workspace name "Acme Inc"
    And the header should show role badge "admin"
    And the navigation link "Users" should be visible
    And the navigation link "Workspace" should be visible
    And local storage should contain key "wa_token" with a non-empty value

  @member @TC-AUTH-002
  Scenario: Member signs in with valid credentials
    Given I am on "/login" with no active session
    When I enter "user@example.com" in the "Email" field
    And I enter "Test@1234" in the "Password" field
    And I click the "Sign in" button
    Then the browser URL should be "/dashboard"
    And I should see the heading "Dashboard"
    And the header should show role badge "member"
    And the navigation link "Users" should not be visible
    And the navigation link "Workspace" should not be visible
    And local storage should contain key "wa_token" with a non-empty value

  @TC-AUTH-003
  Scenario: Invalid password shows error and stays on login
    Given I am on "/login" with no active session
    When I enter "admin@example.com" in the "Email" field
    And I enter "wrong-password" in the "Password" field
    And I click the "Sign in" button
    Then the browser URL should be "/login"
    And I should see an error message containing "Unauthorized"
    And local storage should not contain key "wa_token"

  @regression @TC-AUTH-004
  Scenario: Unknown email shows error and stays on login
    Given I am on "/login" with no active session
    When I enter "nobody@example.com" in the "Email" field
    And I enter "Test@1234" in the "Password" field
    And I click the "Sign in" button
    Then the browser URL should be "/login"
    And I should see an error message containing "Unauthorized"
    And local storage should not contain key "wa_token"

  @regression @TC-AUTH-005
  Scenario: Empty password blocks sign in
    Given I am on "/login" with no active session
    When I enter "admin@example.com" in the "Email" field
    And I click the "Sign in" button
    Then the browser URL should be "/login"
    And local storage should not contain key "wa_token"

  @TC-AUTH-006
  Scenario: Sign in page links to create account
    Given I am on "/login" with no active session
    When I follow the link "Create one"
    Then the browser URL should be "/register"
    And I should see the heading "Create account"

  @regression @TC-AUTH-007
  Scenario: Authenticated user opening login is redirected to dashboard
    Given I am logged in as "user@example.com" with password "Test@1234"
    When I open "/login"
    Then the browser URL should be "/dashboard"