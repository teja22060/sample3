Feature: Workspace user management (RBAC)
  Only admins may list and manage members.

  @smoke @rbac @api
  Scenario: Member cannot access users API
    Given API client authenticated as member for "Acme Inc"
    When I request the members list via API
    Then the API response status should be 403

  @smoke @rbac @api
  Scenario: Admin can list members via API
    Given API client authenticated as admin for "Acme Inc"
    When I request the members list via API
    Then the API response status should be 200

  @smoke @rbac @ui
  Scenario: Member is redirected away from Users page
    Given I am signed in as member on the UI
    When I open the users page in the browser
    Then I should be on the dashboard page

  @smoke @rbac @ui
  Scenario: Admin opens Users page
    Given I am signed in as admin on the UI
    When I open the users page in the browser
    Then I should see the workspace members table