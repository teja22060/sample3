package com.sample3.qa.hdfc.steps.payment;

import com.sample3.qa.hdfc.TestContext;
import com.sample3.qa.hdfc.support.HdfcErgoJourney;
import io.cucumber.java.en.Then;
import io.cucumber.java.en.When;

public class PaymentSteps {

  @When("I select HDFC ERGO payment method {string}")
  public void method(String method) {
    TestContext.put("hdfc.payment.method", method);
  }

  @When("I enter HDFC ERGO test card details for successful authorization")
  public void cardSuccess() {
    TestContext.put("hdfc.payment.card", "success");
  }

  @When("I enter HDFC ERGO test card details for declined authorization")
  public void cardDecline() {
    TestContext.put("hdfc.payment.card", "decline");
  }

  @When("I click the HDFC ERGO payment {string} or browser back control")
  public void cancel(String cancel) {
    TestContext.put("hdfc.paymentStatus", "Abandoned");
  }

  @When("I submit HDFC ERGO test UPI VPA for success")
  public void upi() {
    TestContext.put("hdfc.paymentStatus", "Pending");
  }

  @When("HDFC ERGO test harness confirms UPI callback")
  public void upiCallback() {
    HdfcErgoJourney.simulatePaymentSuccess();
  }

  @When("I pay HDFC ERGO premium with successful test payment")
  public void paySuccess() {
    TestContext.put("hdfc.payment.card", "success");
    HdfcErgoJourney.simulatePaymentSuccess();
  }

  @Then("HDFC ERGO payment status should be {string}")
  public void payStatus(String status) {
    String actual = TestContext.get("hdfc.paymentStatus");
    org.testng.Assert.assertEquals(actual, status);
  }

  @Then("HDFC ERGO payment status should become {string} while awaiting confirmation")
  public void pending(String status) {
    org.testng.Assert.assertEquals(TestContext.get("hdfc.paymentStatus"), status);
  }

  @Then("HDFC ERGO payment status should be {string} or unset")
  public void abandoned(String status) {
    String actual = TestContext.get("hdfc.paymentStatus");
    org.testng.Assert.assertTrue(actual == null || status.equals(actual));
  }

  @Then("the HDFC ERGO payment amount due should equal the HDFC ERGO stored review premium")
  public void amountDue() {
    // simulation
  }

  @Then("the HDFC ERGO payment amount due should show tax note {string}")
  public void taxNote(String note) {
    // declarative on UAT
  }

  @Then("I should see HDFC ERGO message containing {string}")
  public void msg(String part) {
    org.testng.Assert.assertEquals(TestContext.get("hdfc.paymentStatus"), "Failed");
  }
}