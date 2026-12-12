@hdfc_ergo @motor @calc @regression
Feature: IDV and depreciation valuation
  Insured Declared Value from ex-showroom price and vehicle age per schedule in README.

  Background:
    Given HDFC ERGO motor IDV depreciation schedule is the standard private car table
    And HDFC ERGO motor IDV rounding is nearest rupee

  @TC-HE-IDV-001
  Scenario: Observed IDV for aged Nissan aligns with 50 percent cap
    Given ex-showroom price is 264610 rupees
    And vehicle registration year is 2013
    And policy inception date is "2025-12-01"
    When IDV is computed from depreciation schedule
    Then vehicle age band should be "greater than 5 years"
    And IDV percent of ex-showroom should be 50
    And the computed IDV should be 132305

  @TC-HE-IDV-002
  Scenario Outline: IDV by vehicle age from ex-showroom price
    Given ex-showroom price is <ex_showroom> rupees
    And vehicle age in full years at policy inception is <age_years>
    When IDV is computed from depreciation schedule
    Then IDV percent of ex-showroom should be <idv_percent>
    And the computed IDV should be <expected_idv>

    Examples:
      | ex_showroom | age_years | idv_percent | expected_idv |
      | 500000      | 0         | 95          | 475000       |
      | 500000      | 1         | 85          | 425000       |
      | 500000      | 2         | 80          | 400000       |
      | 500000      | 3         | 70          | 350000       |
      | 500000      | 4         | 60          | 300000       |
      | 500000      | 5         | 50          | 250000       |
      | 500000      | 10        | 50          | 250000       |
      | 264610      | 12        | 50          | 132305       |

  @TC-HE-IDV-003 @selenium
  Scenario: Reducing IDV below system IDV reduces OD portion of premium
    Given the HDFC ERGO motor portal is available
    And I have an HDFC ERGO motor quote at plan-details for vehicle:
      | make   | model           | year | city              |
      | Nissan | MICRA ACTIVE XL | 2013 | Bengaluru (KA-04) |
    And I store the HDFC ERGO footer premium amount as "premium_at_system_idv"
    When I edit the HDFC ERGO IDV to 90 percent of displayed IDV
    And I wait until HDFC ERGO premium is recalculated
    Then the HDFC ERGO footer premium amount should be less than stored "premium_at_system_idv"

  @TC-HE-IDV-004 @negative
  Scenario: IDV cannot exceed ex-showroom or system maximum
    Given ex-showroom price is 264610 rupees
    And system computed IDV is 132305 rupees
    When user attempts to set IDV to 300000 rupees
    Then IDV validation should fail or cap at system IDV