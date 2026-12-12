@hdfc_ergo @motor @selenium @regression @calc
Feature: Review summary and declarations
  Final quote recap, premium, tax, and legally required consents before payment (~70% progress).

  Background:
    Given the HDFC ERGO motor portal is available
    And I have an HDFC ERGO motor quote at review step with completed proposer and nominee

  @TC-HE-REV-001
  Scenario: Review displays vehicle plan premium and IDV
    Then I should see the HDFC ERGO heading "Review Policy"
    And the HDFC ERGO journey progress should show "70"
    And the HDFC ERGO review summary should show registration "KA42M4897"
    And the HDFC ERGO review summary should show plan "Comprehensive"
    And the HDFC ERGO review summary should show IDV in rupees
    And the HDFC ERGO review summary should show total premium including GST

  @TC-HE-REV-002
  Scenario: Premium on review matches footer and breakup
    When I store the HDFC ERGO footer premium amount as "review_footer_premium"
    And I open the HDFC ERGO "Premium Breakup" panel on review page
    Then the HDFC ERGO premium breakup total should equal stored "review_footer_premium"
    And the HDFC ERGO premium breakup should list "Goods & Service Tax" at 18 percent

  @TC-HE-REV-003
  Scenario: Declarations must be accepted before pay
    Then I should see the HDFC ERGO declaration checkbox "I agree to the terms and conditions"
    When I click the HDFC ERGO "Proceed to Payment" button without accepting declarations
    Then I should see HDFC ERGO validation error for declarations
    When I accept all HDFC ERGO mandatory declarations
    Then the HDFC ERGO "Proceed to Payment" button should be enabled

  @TC-HE-REV-004
  Scenario: Edit vehicle from review returns to plan-details preserving quote session
    When I click the HDFC ERGO review edit control for vehicle
    Then the browser URL should contain "/plan-details"
    When I navigate back to HDFC ERGO review step
    Then the HDFC ERGO review summary should show registration "KA42M4897"