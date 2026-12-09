Feature: Sign in
  Seeded users from app seed data (password Test@1234).

  @smoke @ui
  Scenario: Admin signs in
    Given I am on the login page
    When I sign in as "admin@example.com" with password "Test@1234"
    Then I should see the dashboard for workspace "Acme Inc"

  @smoke @ui
  Scenario: Member signs in
    Given I am on the login page
    When I sign in as "user@example.com" with password "Test@1234"
    Then I should see the dashboard for workspace "Acme Inc"