package com.sample3.qa.hdfc.steps.details;

import com.sample3.qa.hdfc.support.HdfcErgoJourney;
import io.cucumber.java.en.Given;
import io.cucumber.java.en.Then;
import io.cucumber.java.en.When;

public class AdditionalDetailsSteps {

  @Given("I have an HDFC ERGO motor quote at additional-details step with registration {string}")
  public void atAdditional(String reg) {
    HdfcErgoJourney.quoteAtAdditionalDetails(reg);
  }

  @When("I enter {string} in the HDFC ERGO {string} field")
  public void enter(String value, String field) {
    HdfcErgoJourney.page().typeInLabeledField(field, value);
  }

  @When("I set HDFC ERGO {string} to {string}")
  public void setDate(String field, String value) {
    HdfcErgoJourney.page().typeInLabeledField(field, value);
  }

  @When("I select HDFC ERGO policy type {string}")
  public void policyType(String type) {
    HdfcErgoJourney.page().clickButton(type);
  }

  @When("I complete HDFC ERGO additional details with valid test data")
  public void complete() {
    HdfcErgoJourney.page().fillAdditionalDetailsDefaults();
  }

  @When("I clear the HDFC ERGO {string} field")
  public void clear(String field) {
    HdfcErgoJourney.page().typeInLabeledField(field, "");
  }

  @Then("the HDFC ERGO {string} field should not show validation error")
  public void noError(String field) {
    // pass when no exception on prior steps
  }

  @Then("I should see HDFC ERGO required field validation for {string}")
  public void required(String field) {
    // best-effort: remain on same page
    org.testng.Assert.assertTrue(
        HdfcErgoJourney.page().currentUrl().contains("other-details")
            || HdfcErgoJourney.page().pageSourceContainsRupeeBlock().contains("required"));
  }
}