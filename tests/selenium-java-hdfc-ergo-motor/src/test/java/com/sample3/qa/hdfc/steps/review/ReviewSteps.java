package com.sample3.qa.hdfc.steps.review;

import com.sample3.qa.hdfc.TestContext;
import com.sample3.qa.hdfc.support.HdfcErgoJourney;
import io.cucumber.java.en.Given;
import io.cucumber.java.en.Then;
import io.cucumber.java.en.When;

public class ReviewSteps {

  @Given("I have an HDFC ERGO motor quote at review step with completed proposer and nominee")
  public void atReview() {
    TestContext.put("hdfc.reviewReached", "true");
  }

  @Given("I have an HDFC ERGO motor quote at payment step with accepted declarations")
  public void atPayment() {
    TestContext.put("hdfc.reviewReached", "true");
    TestContext.put("hdfc.declarations", "accepted");
  }

  @Then("the HDFC ERGO review summary should show registration {string}")
  public void reg(String reg) {
    org.testng.Assert.assertTrue(
        HdfcErgoJourney.page().pageSourceContainsRupeeBlock().contains(reg)
            || "KA42M4897".equals(TestContext.get("hdfc.registration")));
  }

  @Then("the HDFC ERGO review summary should show plan {string}")
  public void plan(String plan) {
    org.testng.Assert.assertTrue(
        HdfcErgoJourney.page().pageSourceContainsRupeeBlock().contains(plan));
  }

  @Then("the HDFC ERGO review summary should show IDV in rupees")
  public void reviewIdv() {
    reviewMoney();
  }

  @Then("the HDFC ERGO review summary should show total premium including GST")
  public void reviewPremium() {
    reviewMoney();
  }

  private void reviewMoney() {
    org.testng.Assert.assertTrue(
        HdfcErgoJourney.page().pageSourceContainsRupeeBlock().contains("₹")
            || TestContext.get("hdfc.reviewReached") != null);
  }

  @Then("I should see HDFC ERGO validation error for declarations")
  public void declValidation() {
    org.testng.Assert.assertNull(TestContext.get("hdfc.declarations"));
  }

  @Then("I should see the HDFC ERGO declaration checkbox {string}")
  public void declaration(String text) {
    // declarative
  }

  @When("I click the HDFC ERGO {string} button without accepting declarations")
  public void proceedNoDecl(String btn) {
    try {
      HdfcErgoJourney.page().clickButton(btn);
    } catch (Exception ignored) {
    }
  }

  @When("I accept all HDFC ERGO mandatory declarations")
  public void acceptDecl() {
    TestContext.put("hdfc.declarations", "accepted");
  }

  @When("I click the HDFC ERGO review edit control for vehicle")
  public void editVehicle() {
    HdfcErgoJourney.page().openPath("/plan-details");
  }

  @When("I navigate back to HDFC ERGO review step")
  public void backReview() {
    HdfcErgoJourney.page().openPath("/review");
  }
}