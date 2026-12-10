@regression
Feature: Register
  New users receive a workspace and admin role

  Background:
    Given the application UI is available

  Scenario: Register a new user
    When I register with unique email and workspace "QA Workspace"
    Then I should be on the dashboard page

  Scenario: Duplicate email is rejected
    When I register with email "admin@example.com" and password "Test@1234" and name "Duplicate"
    Then I should see register error