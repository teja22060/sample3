Feature: Dashboard statistics
  Workspace-scoped stats require X-Workspace-Id.

  @smoke @api
  Scenario: Admin loads dashboard stats via API
    Given API client authenticated as admin for "Acme Inc"
    When I request dashboard stats via API
    Then the API response status should be 200
    And dashboard stats should include workspace name "Acme Inc"

  @smoke @ui
  Scenario: Admin sees dashboard cards in the UI
    Given I am signed in as admin on the UI
    When I open the dashboard page in the browser
    Then I should see dashboard stat "Total members"