@smoke @selenium @regression
Feature: Create account
  New users register with email, password, and optional workspace name.
  Creator becomes admin of a new workspace with a join code.
  Route: /register → /dashboard

  Background:
    Given the API and UI are available

  @TC-AUTH-010
  # TC-AUTH-010 | P0 | Positive — New registration
  Scenario: User registers with a new email and workspace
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
    And the navigation link "Users" should be visible
    And local storage should contain key "wa_token" with a non-empty value

  @TC-AUTH-011
  # TC-AUTH-011 | P1 | Negative — Duplicate email
  Scenario: Duplicate email shows registration error
    Given I am on "/register" with no active session
    When I enter "Existing User" in the "Full name" field
    And I enter "admin@example.com" in the "Email" field
    And I enter "Test@1234" in the "Password" field
    And I click the "Create account" button
    Then the browser URL should be "/register"
    And I should see an error message containing "already registered"