@razorpay @onboarding @regression @no_browser
Feature: Entity-specific document and KYC matrix
  Data-driven expectations without UI automation tags (glue can assert JSON rules).

  Background:
    Given Razorpay onboarding test data is loaded from "features/razorpay_onboarding/mock_data"

  @TC-RZ-MATRIX-001
  Scenario Outline: Required uploads and skipped steps per entity
    Then mock entity "<entity_key>" should require documents:
      | document_key   | required   |
      | moa            | <moa>      |
      | aoa            | <aoa>      |
      | llp_agreement  | <llp>      |
      | partnership_deed | <deed>   |
      | trust_deed     | <trust>    |
      | society_registration | <soc> |
    And mock entity "<entity_key>" board resolution requirement should be <board_res>
    And mock entity "<entity_key>" PAN fourth character should be "<pan_char>"

    Examples:
      | entity_key        | moa   | aoa   | llp   | deed  | trust | soc   | board_res | pan_char |
      | private_limited   | true  | true  | false | false | false | false | true      | C        |
      | public_limited    | true  | true  | false | false | false | false | true      | C        |
      | section_8_company | true | true  | false | false | false | false | true      | C        |
      | llp               | false | false | true  | false | false | false | true      | F        |
      | partnership       | false | false | false | true  | false | false | true      | F        |
      | proprietorship    | false | false | false | false | false | false | false     | P        |
      | trust             | false | false | false | false | true  | false | true      | T        |
      | society           | false | false | false | false | false | true  | true      | J        |
      | huf               | false | false | false | false | false | false | false     | H        |
      | government        | false | false | false | false | false | false | true      | G        |
      | judicial_person   | false | false | false | false | false | false | true      | J        |
      | local_authority   | false | false | false | false | false | false | true      | L        |
      | unregistered      | false | false | false | false | false | false | false     | P        |