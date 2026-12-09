Feature: Join workspace with code
  Demo join code ACME2024 on seeded Acme Inc workspace.

  @regression @ui
  Scenario: New user registers and joins Acme with join code
    Given I register a unique user with workspace "QA Temp"
    When I join workspace with code "ACME2024"
    Then I should see the dashboard for workspace "Acme Inc"