@hdfc_ergo @motor @calc @regression
Feature: Premium breakup and GST calculation
  Validate insurer premium arithmetic: OD, NCB on OD, TP, 18% GST, total — using observed and generalized examples.

  Background:
    Given HDFC ERGO motor GST rate is 18 percent
    And HDFC ERGO motor premium rounding is nearest rupee

  @TC-HE-CALC-001
  Scenario: Observed Nissan 2013 quote matches documented breakup
    Given HDFC ERGO motor premium components are:
      | component              | amount |
      | Basic OD Premium       | 5603   |
      | NCB discount percent   | 20     |
      | Basic Third Party      | 3416   |
    When HDFC ERGO motor premium is calculated per standard breakup rules
    Then the NCB discount amount should be 1121
    And the net OD premium should be 4482
    And the net taxable premium before GST should be 7898
    And the GST amount should be 1422
    And the total premium including GST should be 9320

  @TC-HE-CALC-002
  Scenario: GST is applied on net premium after NCB not on gross OD
    Given basic OD premium is 5603
    And NCB discount percent is 20
    And basic third party premium is 3416
    When net taxable premium is computed as net OD plus third party premium
    Then NCB discount amount should be 1121
    And GST should be calculated on 7898 not on 5603

  @TC-HE-CALC-003
  Scenario Outline: NCB reduces OD only — sample percentages
    Given basic OD premium is <basic_od>
    And NCB discount percent is <ncb_pct>
    And basic third party premium is <tp>
    When HDFC ERGO motor premium is calculated per standard breakup rules
    Then the NCB discount amount should be <ncb_amt>
    And the net taxable premium before GST should be <net_before_gst>
    And the GST amount should be <gst>
    And the total premium including GST should be <total>

    Examples:
      | basic_od | ncb_pct | tp   | ncb_amt | net_before_gst | gst  | total |
      | 5603     | 0       | 3416 | 0       | 9019           | 1623 | 10642 |
      | 5603     | 20      | 3416 | 1121    | 7898           | 1422 | 9320  |
      | 5603     | 25      | 3416 | 1401    | 7618           | 1371 | 8989  |
      | 8000     | 20      | 3416 | 1600    | 9816           | 1767 | 11583 |
      | 4500     | 35      | 3416 | 1575    | 6341           | 1141 | 7482  |

  @TC-HE-CALC-004 @selenium
  Scenario: Premium breakup modal matches footer total on plan-details
    Given the HDFC ERGO motor portal is available
    And I have an HDFC ERGO motor quote at plan-details for vehicle:
      | make   | model           | year | city              |
      | Nissan | MICRA ACTIVE XL | 2013 | Bengaluru (KA-04) |
    When I open the HDFC ERGO "Premium Breakup" panel
    Then the HDFC ERGO premium breakup should list "Basic OD Premium"
    And the HDFC ERGO premium breakup should list "Basic Third Party Premium"
    And the HDFC ERGO premium breakup should list "Goods & Service Tax"
    And the HDFC ERGO premium breakup total should equal the HDFC ERGO footer premium amount
    When I click the HDFC ERGO "Okay" button on the premium breakup
    Then the HDFC ERGO premium breakup panel should not be visible