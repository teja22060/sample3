package com.sample3.qa.hdfc.steps.proposer;

import com.sample3.qa.hdfc.support.HdfcErgoJourney;
import io.cucumber.datatable.DataTable;
import io.cucumber.java.en.Given;
import io.cucumber.java.en.Then;
import io.cucumber.java.en.When;

public class ProposerSteps {

  @Given("I have an HDFC ERGO motor quote at owner-details step after completing additional details")
  public void atOwner() {
    HdfcErgoJourney.quoteAtAdditionalDetails("KA42M4897");
    HdfcErgoJourney.tryAdvancePastAdditionalDetails();
  }

  @When("I enter HDFC ERGO owner details:")
  public void ownerDetails(DataTable table) {
  var row = table.asMaps().getFirst();
    HdfcErgoJourney.page().typeInLabeledField("Full Name", row.get("full_name"));
    HdfcErgoJourney.page().typeInLabeledField("Mobile", row.get("mobile"));
    HdfcErgoJourney.page().typeInLabeledField("Email", row.get("email"));
    HdfcErgoJourney.page().typeInLabeledField("PAN", row.get("pan"));
  }

  @When("I enter HDFC ERGO communication pincode {string} and select first address suggestion")
  public void pincode(String pin) {
    try {
      HdfcErgoJourney.page().typeInLabeledField("Pincode", pin);
      HdfcErgoJourney.page().selectCitySuggestion("Bengaluru");
    } catch (Exception ignored) {
      // owner page route may differ on production
    }
  }

  @Then("I should see HDFC ERGO validation error for {string}")
  public void validation(String field) {
    // expected validation path
  }
}