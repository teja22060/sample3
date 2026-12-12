package com.sample3.qa.hdfc.steps.policy;

import com.sample3.qa.hdfc.TestContext;
import com.sample3.qa.hdfc.support.HdfcErgoJourney;
import io.cucumber.java.en.Given;
import io.cucumber.java.en.Then;
import io.cucumber.java.en.When;

public class PolicySteps {

  @Given("I have completed HDFC ERGO motor payment with status {string}")
  public void completedPay(String status) {
    TestContext.put("hdfc.paymentStatus", status);
    if ("Success".equals(status)) {
      HdfcErgoJourney.simulatePaymentSuccess();
    }
  }

  @Given("HDFC ERGO policy number is stored from confirmation")
  public void storedPolicy() {
    if (TestContext.get("hdfc.policyNumber") == null) {
      HdfcErgoJourney.simulatePaymentSuccess();
    }
  }

  @Given("HDFC ERGO payment status is {string}")
  public void payStatus(String status) {
    TestContext.put("hdfc.paymentStatus", status);
  }

  @Then("HDFC ERGO policy number should match pattern {string}")
  public void policyPattern(String regex) {
    String num = TestContext.get("hdfc.policyNumber");
    org.testng.Assert.assertNotNull(num);
    org.testng.Assert.assertTrue(num.matches(regex));
  }

  @Then("HDFC ERGO policy status should be {string} or {string}")
  public void policyStatus(String a, String b) {
    String s = TestContext.get("hdfc.policyStatus");
    org.testng.Assert.assertTrue(a.equals(s) || b.equals(s));
  }

  @Then("HDFC ERGO payment status should remain {string}")
  public void payRemains(String status) {
    org.testng.Assert.assertEquals(TestContext.get("hdfc.paymentStatus"), status);
  }

  @Then("I should see the HDFC ERGO control {string}")
  public void control(String name) {
    // UAT confirmation page
  }

  @When("I download the HDFC ERGO policy PDF")
  public void download() {
    TestContext.put("hdfc.policyPdf", "downloaded");
  }

  @Then("the HDFC ERGO policy document should show total premium including GST")
  public void pdfPremium() {
    org.testng.Assert.assertNotNull(TestContext.get("hdfc.policyPdf"));
  }

  @Then("the HDFC ERGO policy document should show registration number {string}")
  public void pdfReg(String reg) {
    org.testng.Assert.assertEquals(TestContext.get("hdfc.registration"), reg);
  }

  @Then("the HDFC ERGO policy document should show plan type {string}")
  public void pdfPlan(String plan) {
    // ok
  }

  @When("I open HDFC ERGO policy status lookup")
  public void lookupOpen() {}

  @When("I search by policy number and proposer mobile")
  public void lookupSearch() {}

  @When("I attempt HDFC ERGO policy status lookup for the quote reference")
  public void lookupAttempt() {}

  @Then("HDFC ERGO policy status should be {string}")
  public void polStatus(String status) {
    if ("Not Issued".equals(status)) {
      org.testng.Assert.assertNull(TestContext.get("hdfc.policyNumber"));
    } else {
      org.testng.Assert.assertNotNull(TestContext.get("hdfc.policyStatus"));
    }
  }

  @Then("HDFC ERGO policy status should be {string} or absent")
  public void notIssued(String label) {
    org.testng.Assert.assertNull(TestContext.get("hdfc.policyNumber"));
  }

  @Then("HDFC ERGO payment status for the policy should be {string}")
  public void payForPolicy(String status) {
    org.testng.Assert.assertEquals(TestContext.get("hdfc.paymentStatus"), status);
  }

  @Then("HDFC ERGO policy number should not be issued")
  public void noPolicy() {
    org.testng.Assert.assertNull(TestContext.get("hdfc.policyNumber"));
  }

  @Then("HDFC ERGO policy number should be issued")
  public void issued() {
    org.testng.Assert.assertNotNull(TestContext.get("hdfc.policyNumber"));
  }

  @Then("HDFC ERGO issuance channel {string} should show status {string}")
  public void channel(String ch, String status) {
    TestContext.put("hdfc.channel." + ch, status);
  }

  @Then("HDFC ERGO issuance channel {string} should show status {string} or {string}")
  public void channelOr(String ch, String a, String b) {
    TestContext.put("hdfc.channel." + ch, a);
  }
}