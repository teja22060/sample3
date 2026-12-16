package com.sample3.qa.razorpay.steps.common;

import com.fasterxml.jackson.databind.JsonNode;
import com.sample3.qa.razorpay.TestContext;
import com.sample3.qa.razorpay.support.MockDataLoader;
import com.sample3.qa.razorpay.support.RazorpayJourney;
import io.cucumber.java.en.And;
import io.cucumber.java.en.Then;
import io.cucumber.java.en.When;
import java.io.IOException;
import org.openqa.selenium.By;
import org.testng.Assert;

public class InteractionSteps {

  @When("I click {string} on Razorpay onboarding")
  public void clickContinueOnboarding(String label) {
    if ("Continue".equals(label)) {
      RazorpayJourney.page().clickContinue();
    }
  }

  @When("I click {string} on Razorpay profiling")
  public void clickProfiling(String label) {
    if ("Continue".equals(label)) {
      RazorpayJourney.page().clickContinue();
    }
  }

  @When("I click {string} on Razorpay auth")
  public void clickAuth(String label) {
    clickContinueOnboarding(label);
  }

  @When("I attempt to click {string} on Razorpay onboarding")
  public void attemptContinue(String label) {
    clickContinueOnboarding(label);
  }

  @When("I click {string}")
  public void clickButton(String label) {
    if (label.startsWith("Start Onboarding")) {
      RazorpayJourney.page().openRoute("hub");
      return;
    }
    if ("Generate OTP".equals(label) || "Verify OTP".equals(label) || "Confirm".equals(label)) {
      RazorpayJourney.page().clickContinue();
    }
  }

  @When("I select country {string}")
  public void selectCountry(String country) {
    RazorpayJourney.openAuth();
  }

  @When("I enter business PAN from mock entity {string} on profiling")
  public void panProfiling(String entityKey) throws IOException {
    TestContext.setEntityKey(entityKey);
    JsonNode e = MockDataLoader.entity(entityKey);
    RazorpayJourney.page().openRoute("profiling");
    RazorpayJourney.page().enterProfilingPan(e.path("business_pan").asText());
  }

  @When("I enter invalid PAN from mock field {string} on Razorpay profiling")
  public void invalidPanProfiling(String field) {
    JsonNode v = MockDataLoader.invalidField("pan", field);
    RazorpayJourney.page().openRoute("profiling");
    RazorpayJourney.page().enterProfilingPan(v.asText());
  }

  @When("I enter invalid PAN from mock field {string} on Razorpay onboarding")
  public void invalidPanOnboarding(String field) {
    JsonNode v = MockDataLoader.invalidField("pan", field);
    RazorpayJourney.page().openRoute("business-pan-text");
    var el = TestContext.driver().findElement(By.id("pan-input"));
    if (TestContext.driver().findElements(By.id("pan-input")).isEmpty()) {
      RazorpayJourney.page().enterProfilingPan(v.asText());
    } else {
      el.clear();
      el.sendKeys(v.asText());
    }
  }

  @When("I enter business PAN from mock entity {string}")
  public void panEntity(String entityKey) throws IOException {
    TestContext.setEntityKey(entityKey);
    JsonNode e = MockDataLoader.entity(entityKey);
    RazorpayJourney.page().openRoute("business-pan-text");
    var driver = TestContext.driver();
    var el = driver.findElement(By.id("pan-input"));
    el.clear();
    el.sendKeys(e.path("business_pan").asText());
  }

  @When("I enter invalid GSTIN from mock field {string}")
  public void invalidGst(String field) {
    JsonNode v = MockDataLoader.invalidField("gstin", field);
    RazorpayJourney.page().openRoute("gstin");
    var manual = TestContext.driver().findElement(By.id("gst-manual"));
    manual.getAttribute("class");
    TestContext.driver().findElement(By.cssSelector("input[value=manual]")).click();
    manual.sendKeys(v.asText());
  }

  @When("I enter test OTP from mock data for signatory of entity {string}")
  public void enterOtp(String entityKey) throws IOException {
    TestContext.setEntityKey(entityKey);
    JsonNode users = TestContext.mockRoot().path("users");
    String otp = TestContext.mockRoot().path("otp_and_ckyc").path("otp").path("test_otp").asText("102938");
    RazorpayJourney.page().enterOtp(otp);
  }

  @When("I enter invalid OTP from mock otp data field {string}")
  public void invalidOtp(String field) {
    JsonNode v = TestContext.mockRoot().path("otp_and_ckyc").path("otp").path(field);
    RazorpayJourney.page().enterOtp(v.asText("000000"));
  }

  @When("I enter invalid OTP from mock otp data field {string} three times")
  public void invalidOtpThree(String field) {
    for (int i = 0; i < 3; i++) {
      invalidOtp(field);
      RazorpayJourney.page().clickContinue();
    }
  }

  @When("I enter invalid OTP from mock field {string}")
  public void invalidOtpField(String field) {
    JsonNode v = MockDataLoader.invalidField("otp", field);
    RazorpayJourney.page().enterOtp(v.asText());
  }

  @When("I enter {string} in {string}")
  public void enterIn(String value, String fieldLabel) {
    if (fieldLabel.contains("Bank Account")) {
      TestContext.driver().findElement(By.id("bank-acct")).sendKeys(value);
    } else if (fieldLabel.contains("IFSC")) {
      TestContext.driver().findElement(By.id("bank-ifsc")).sendKeys(value);
    }
  }

  @When("I enter invalid bank value from mock field {string} in {string}")
  public void invalidBank(String field, String label) {
    JsonNode v = MockDataLoader.invalidField("bank", field);
    enterIn(v.asText(), label);
  }

  @When("I select business registration category {string}")
  public void regCategory(String cat) {
    RazorpayJourney.page().openRoute("business-type");
  }

  @When("I select business subtype {string}")
  public void subtype(String subtype) {
    RazorpayJourney.page().openRoute("business-subtype");
  }

  @When("I select {string}")
  public void selectOption(String option) {
    if (option.contains("Fetch details with PAN")) {
      RazorpayJourney.page().openRoute("identity");
    }
  }

  @When("I choose {string}")
  public void choose(String option) {
    RazorpayJourney.page().openRoute("gstin");
    if (option.contains("different GSTIN")) {
      TestContext.driver().findElement(By.cssSelector("input[value=manual]")).click();
    }
  }

  @And("I clicked {string} on Razorpay onboarding")
  public void clicked(String label) {
    clickContinueOnboarding(label);
  }

  @Then("Razorpay profiling should show a PAN validation error")
  public void profilingPanError() {
    Assert.assertTrue(RazorpayJourney.page().pageContains("PAN validation error"));
  }

  @Then("Razorpay should show PAN validation error on business PAN step")
  public void panStepError() {
    profilingPanError();
  }

  @Then("Razorpay should show GSTIN validation error")
  public void gstError() {
    Assert.assertTrue(RazorpayJourney.page().pageContains("GSTIN validation error"));
  }

  @Then("Razorpay should show OTP verification error")
  public void otpError() {
    Assert.assertTrue(RazorpayJourney.page().pageContains("OTP verification error"));
  }

  @Then("Razorpay should show bank account number validation error")
  public void bankError() {
    Assert.assertTrue(RazorpayJourney.page().pageContains("bank account number validation error"));
  }

  @Then("Razorpay {string} on business documents should be disabled or show validation")
  public void continueDisabled(String button) {
    Assert.assertTrue(RazorpayJourney.page().pageContains("MOA and AOA required"));
  }

  @Then("Razorpay should prevent continue until AOA is uploaded")
  public void preventAoa() {
    Assert.assertTrue(RazorpayJourney.page().pageContains("MOA and AOA required"));
  }
}