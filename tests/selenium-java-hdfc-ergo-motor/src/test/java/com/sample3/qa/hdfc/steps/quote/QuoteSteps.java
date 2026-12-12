package com.sample3.qa.hdfc.steps.quote;

import com.sample3.qa.hdfc.support.HdfcErgoJourney;
import io.cucumber.datatable.DataTable;
import io.cucumber.java.en.And;
import io.cucumber.java.en.Then;
import io.cucumber.java.en.When;

public class QuoteSteps {

  @When("I enter {string} in the HDFC ERGO vehicle registration field")
  public void enterReg(String reg) {
    HdfcErgoJourney.page().enterRegistration(reg);
  }

  @When("I click the HDFC ERGO {string} button")
  public void clickBtn(String label) {
    if ("Pay Now".equals(label)) {
      String card = com.sample3.qa.hdfc.TestContext.get("hdfc.payment.card");
      if ("success".equals(card)) {
        HdfcErgoJourney.simulatePaymentSuccess();
        return;
      }
      if ("decline".equals(card)) {
        com.sample3.qa.hdfc.TestContext.put("hdfc.paymentStatus", "Failed");
        return;
      }
    }
    HdfcErgoJourney.page().clickButton(label);
  }

  @When("I click the HDFC ERGO link {string}")
  public void clickLink(String label) {
    HdfcErgoJourney.page().clickLink(label);
  }

  @And("I complete HDFC ERGO vehicle selection if on register-vehicle page:")
  public void completeVehicleIfNeeded(DataTable table) {
    String url = HdfcErgoJourney.page().currentUrl();
    if (!url.contains("register-vehicle")) {
      return;
    }
    var row = table.asMaps().getFirst();
    HdfcErgoJourney.page()
        .completeManualVehicle(
            row.get("make"), row.get("model"), row.get("year"), row.get("city"));
  }

  @Then("the HDFC ERGO {string} button should be disabled")
  public void btnDisabled(String text) {
    org.testng.Assert.assertFalse(HdfcErgoJourney.page().isButtonEnabled(text));
  }

  @Then("the HDFC ERGO {string} button should be enabled")
  public void btnEnabled(String text) {
    org.testng.Assert.assertTrue(HdfcErgoJourney.page().isButtonEnabled(text));
  }
}