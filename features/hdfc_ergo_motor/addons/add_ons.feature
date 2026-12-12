@hdfc_ergo @motor @selenium @regression
Feature: Add-ons and additional covers
  Optional covers at ~25% progress; selections change premium and appear in breakup.

  Background:
    Given the HDFC ERGO motor portal is available
    And I have an HDFC ERGO motor quote at add-ons step for vehicle:
      | make   | model           | year | city              |
      | Nissan | MICRA ACTIVE XL | 2013 | Bengaluru (KA-04) |

  @TC-HE-ADD-001
  Scenario: Add-ons page shows cover sections and priced add-ons
    Then I should see the HDFC ERGO heading "Add Ons and Additional Covers"
    And the HDFC ERGO journey progress should show "25"
    And I should see the HDFC ERGO section "Cover"
    And I should see the HDFC ERGO section "Add Ons"
    And I should see the HDFC ERGO add-on "Enhanced Roadside Assistance" priced at 150 rupees
    And I should see the HDFC ERGO add-on "Emergency Assistance" priced at 25 rupees
    And I should see the HDFC ERGO add-on "Emergency Assistance Wider" priced at 499 rupees
    And I should see the HDFC ERGO section "Optional Covers"

  @TC-HE-ADD-002 @calc
  Scenario: Selecting priced add-on increases total premium including GST
    Given I store the HDFC ERGO footer premium amount as "premium_before_addon"
    When I select HDFC ERGO add-on "Enhanced Roadside Assistance"
    And I wait until HDFC ERGO premium is recalculated
    Then the HDFC ERGO footer premium amount should be greater than stored "premium_before_addon"
    When I open the HDFC ERGO "Premium Breakup" panel
    Then the HDFC ERGO premium breakup should list add-on "Enhanced Roadside Assistance" at 150 rupees

  @TC-HE-ADD-003
  Scenario: Deselecting add-on restores lower premium
    When I select HDFC ERGO add-on "Emergency Assistance"
    And I wait until HDFC ERGO premium is recalculated
    And I store the HDFC ERGO footer premium amount as "premium_with_addon"
    When I deselect HDFC ERGO add-on "Emergency Assistance"
    And I wait until HDFC ERGO premium is recalculated
    Then the HDFC ERGO footer premium amount should be less than stored "premium_with_addon"

  @TC-HE-ADD-004
  Scenario: Proceed from add-ons opens additional details
    When I click the HDFC ERGO "Proceed" button
    Then the browser URL should contain "/other-details"
    And I should see the HDFC ERGO heading "Additional Details"
    And the HDFC ERGO journey progress should show "40"