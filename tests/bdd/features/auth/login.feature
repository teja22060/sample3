@smoke @regression
Feature: Login
  As a workspace user
  I want to sign in with email and password
  So that I can access my dashboard

  Background:
    Given the application UI is available

  @admin
  Scenario: Admin logs in successfully
    When I log in as admin
    Then I should be on the dashboard page

  @member
  Scenario: Member logs in successfully
    When I log in as member
    Then I should be on the dashboard page

  Scenario: Wrong password shows error
    When I attempt login with email "admin@example.com" and password "wrong-password"
    Then I should see the login page
    And I should see login error