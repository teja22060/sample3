package com.sample3.qa.razorpay.steps.navigation;

import com.sample3.qa.razorpay.TestContext;
import com.sample3.qa.razorpay.support.RazorpayJourney;
import io.cucumber.java.en.Given;

public class ReachSteps {

  @Given("I completed Razorpay auth for mock user {string} with country {string}")
  public void authDone(String userId, String country) {
    TestContext.put("userId", userId);
    RazorpayJourney.openAuth();
    RazorpayJourney.page().clickContinue();
    RazorpayJourney.page().openRoute("profiling");
  }

  @Given("I reached Razorpay onboarding business details for mock entity {string}")
  public void businessDetails(String entityKey) {
    TestContext.setEntityKey(entityKey);
    RazorpayJourney.page().openRoute("business-type");
  }

  @Given("I reached Razorpay business PAN upload for mock entity {string}")
  public void panUpload(String entityKey) {
    TestContext.setEntityKey(entityKey);
    RazorpayJourney.page().openRoute("business-pan-upload");
  }

  @Given("I reached Razorpay business PAN preview for mock entity {string}")
  public void panPreview(String entityKey) {
    TestContext.setEntityKey(entityKey);
    RazorpayJourney.page().openRoute("business-pan-text");
  }

  @Given("I reached Razorpay date of incorporation step for mock entity {string}")
  public void incorporation(String entityKey) {
    TestContext.setEntityKey(entityKey);
    RazorpayJourney.page().openRoute("incorporation");
  }

  @Given("I reached Razorpay brand name step for mock entity {string}")
  public void brand(String entityKey) {
    TestContext.setEntityKey(entityKey);
    RazorpayJourney.page().openRoute("brand");
  }

  @Given("I completed Razorpay business details review for mock entity {string}")
  public void reviewBusiness(String entityKey) {
    TestContext.setEntityKey(entityKey);
    RazorpayJourney.page().openRoute("documents");
  }

  @Given("I completed Razorpay business documents review for mock entity {string}")
  public void reviewDocs(String entityKey) {
    TestContext.setEntityKey(entityKey);
    RazorpayJourney.page().openRoute("board");
  }

  @Given("I reached Razorpay identity verification for mock entity {string}")
  public void identity(String entityKey) {
    TestContext.setEntityKey(entityKey);
    RazorpayJourney.page().openRoute("identity");
  }

  @Given("I reached Razorpay CKYC OTP entry for mock entity {string}")
  public void otpEntry(String entityKey) {
    TestContext.setEntityKey(entityKey);
    RazorpayJourney.page().openRoute("otp-enter");
  }

  @Given("I reached Razorpay signatory PAN document upload for mock entity {string}")
  public void signatoryUpload(String entityKey) {
    TestContext.setEntityKey(entityKey);
    RazorpayJourney.page().openRoute("signatory-pan-upload");
  }

  @Given("I completed signatory CKYC for mock entity {string}")
  public void signatoryCkyc(String entityKey) {
    TestContext.setEntityKey(entityKey);
    RazorpayJourney.page().openRoute("address");
  }

  @Given("I confirmed registered address for mock entity {string}")
  public void addressConfirmed(String entityKey) {
    TestContext.setEntityKey(entityKey);
    RazorpayJourney.page().openRoute("bank");
  }
}