package com.sample3.qa.razorpay.steps.journey;

import com.sample3.qa.razorpay.TestContext;
import com.sample3.qa.razorpay.support.RazorpayJourney;
import io.cucumber.java.en.When;

public class JourneySteps {

  @When("I complete Razorpay merchant profiling for mock entity {string}")
  public void profiling(String entityKey) {
    TestContext.setEntityKey(entityKey);
    RazorpayJourney.page().openRoute("profiling");
  }

  @When("I complete Razorpay business details milestone for mock entity {string}")
  public void businessDetails(String entityKey) {
    TestContext.setEntityKey(entityKey);
    RazorpayJourney.page().openRoute("review-business");
  }

  @When("I complete Razorpay business documents milestone for mock entity {string}")
  public void documents(String entityKey) {
    TestContext.setEntityKey(entityKey);
    RazorpayJourney.page().openRoute("review-docs");
  }

  @When("I complete Razorpay KYC milestone for mock entity {string}")
  public void kyc(String entityKey) {
    TestContext.setEntityKey(entityKey);
    RazorpayJourney.page().openRoute("dashboard");
  }

  @When("I completed Razorpay payments onboarding through bank step for mock entity {string}")
  public void throughBank(String entityKey) {
    TestContext.setEntityKey(entityKey);
    RazorpayJourney.page().openRoute("dashboard");
  }

  @When("I uploaded required business documents for mock entity {string}")
  public void uploadedDocs(String entityKey) {
    TestContext.setEntityKey(entityKey);
    RazorpayJourney.page().openRoute("gstin");
  }
}