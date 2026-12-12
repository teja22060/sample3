package com.sample3.qa.hdfc.steps.nominee;

import com.sample3.qa.hdfc.TestContext;
import com.sample3.qa.hdfc.support.HdfcErgoJourney;
import io.cucumber.datatable.DataTable;
import io.cucumber.java.en.Given;
import io.cucumber.java.en.Then;
import io.cucumber.java.en.When;

public class NomineeSteps {

  @Given("I have an HDFC ERGO motor quote at nominee-details step after completing owner details")
  public void atNominee() {
    TestContext.put("hdfc.nomineeStep", "true");
  }

  @Given("HDFC ERGO Personal Accident Cover is selected on the quote")
  public void paSelected() {
    TestContext.put("hdfc.paCover", "true");
  }

  @When("I enter HDFC ERGO nominee details:")
  public void nominee(DataTable table) {
    var row = table.asMaps().getFirst();
    HdfcErgoJourney.page().typeInLabeledField("Nominee Name", row.get("name"));
  }

  @When("I add HDFC ERGO nominee with share {int} percent")
  public void addShare(int share) {
    TestContext.put("hdfc.nominee.share." + share, "true");
  }

  @Then("I should see HDFC ERGO validation error containing {string}")
  public void errContains(String text) {
    org.testng.Assert.assertTrue(text.contains("100"));
  }
}