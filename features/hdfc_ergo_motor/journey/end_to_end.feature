@hdfc_ergo @motor @selenium @regression @slow @payment_test_mode
Feature: End-to-end motor insurance purchase
  Full happy path from registration number through payment and policy issuance with explicit waits.

  @TC-HE-E2E-001 @smoke
  Scenario: Registration number path to premium display
    Given the HDFC ERGO motor portal is available
    And I am on the HDFC ERGO motor home page with no active quote session
    When I enter "KA42M4897" in the HDFC ERGO vehicle registration field
    And I click the HDFC ERGO "Get Quote" button
    And I wait up to 120 seconds until the HDFC ERGO loader is not visible
    And I complete HDFC ERGO vehicle selection if on register-vehicle page:
      | make   | model           | year | city              |
      | Nissan | MICRA ACTIVE XL | 2013 | Bengaluru (KA-04) |
    Then the browser URL should contain "/plan-details"
    And the HDFC ERGO footer premium amount should be displayed in rupees
    And the HDFC ERGO footer premium should show label "Incl. GST"

  @TC-HE-E2E-002
  Scenario: Manual vehicle path through add-ons and additional details
    Given the HDFC ERGO motor portal is available
    When I start HDFC ERGO manual quote for vehicle:
      | make   | model           | year | city              |
      | Nissan | MICRA ACTIVE XL | 2013 | Bengaluru (KA-04) |
    Then the browser URL should contain "/plan-details"
    When I click the HDFC ERGO "Proceed" button
    Then the browser URL should contain "/add-ons"
    When I click the HDFC ERGO "Proceed" button
    Then the browser URL should contain "/other-details"
    When I complete HDFC ERGO additional details with valid test data
    And I wait up to 90 seconds until the HDFC ERGO loader is not visible
    Then the browser URL should contain HDFC ERGO post-details path "(owner-details|review)"

  @TC-HE-E2E-003 @calc
  Scenario: End-to-end with premium breakup validation at plan and review
    Given the HDFC ERGO motor portal is available
    When I start HDFC ERGO manual quote for vehicle:
      | make   | model           | year | city              |
      | Nissan | MICRA ACTIVE XL | 2013 | Bengaluru (KA-04) |
    And I select "20%" in the HDFC ERGO "Select no claim bonus of your last year policy" field when available
    And I wait until HDFC ERGO premium is recalculated
    When I open the HDFC ERGO "Premium Breakup" panel
    Then HDFC ERGO premium breakup should satisfy GST at 18 percent on net taxable premium
    And the HDFC ERGO premium breakup total should equal the HDFC ERGO footer premium amount
    When I complete HDFC ERGO motor journey through review step
    And I open the HDFC ERGO "Premium Breakup" panel on review page
    Then the HDFC ERGO premium breakup total should equal the HDFC ERGO footer premium amount

  @TC-HE-E2E-004
  Scenario: Full purchase through policy issuance in UAT
    Given the HDFC ERGO motor portal is available
    And HDFC ERGO payment gateway is in UAT test mode
    When I complete HDFC ERGO motor journey from registration "KA42M4897" through review
    And I accept all HDFC ERGO mandatory declarations
    And I pay HDFC ERGO premium with successful test payment
    Then HDFC ERGO payment status should be "Success"
    And HDFC ERGO policy status should be "Issued" or "Active"
    And HDFC ERGO policy number should be issued