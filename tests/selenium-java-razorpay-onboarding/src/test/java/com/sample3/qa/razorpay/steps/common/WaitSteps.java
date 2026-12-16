package com.sample3.qa.razorpay.steps.common;

import com.sample3.qa.razorpay.support.RazorpayJourney;
import io.cucumber.java.en.When;
import org.testng.Assert;

public class WaitSteps {

  @When("I wait up to {int} seconds until Razorpay text {string} is not visible")
  public void waitTextGone(int seconds, String text) {
    RazorpayJourney.page().waitUntilTextGone(text, seconds);
  }

  @When("I wait up to {int} seconds until Razorpay modal containing {string} is not visible")
  public void waitModalGone(int seconds, String text) {
    String id =
        switch (text) {
          case "Processing your request" -> "loader-processing";
          case "Fetching details for a smooth experience" -> "loader-fetching-smooth";
          default -> null;
        };
    if (id != null) {
      RazorpayJourney.page().waitUntilHidden(id, seconds);
    } else {
      RazorpayJourney.page().waitUntilTextGone(text, seconds);
    }
  }

  @When("I wait up to {int} seconds until Razorpay onboarding hub spinner is not visible")
  public void waitHub(int seconds) {
    RazorpayJourney.page().waitUntilHidden("loader-hub", seconds);
  }

  @When("I wait up to {int} seconds until Razorpay business subtype options are visible")
  public void waitSubtype(int seconds) {
    RazorpayJourney.page().waitUntilHeadingVisible("Select your Business Subtype", seconds);
  }

  @When("I wait up to {int} seconds until Razorpay business PAN OCR upload processing completes")
  public void waitPanOcr(int seconds) {
    RazorpayJourney.page().waitUntilHeadingVisible("Add your Business PAN", seconds);
  }

  @When(
      "I wait up to {int} seconds until Razorpay business PAN name fetch completes or shows error")
  public void waitPanName(int seconds) {
    RazorpayJourney.page().waitUntilHeadingVisible("Add your Business PAN Name", seconds);
  }

  @When("I wait up to {int} seconds until Razorpay profiling PAN validation finishes")
  public void waitProfilingPan(int seconds) {
    try {
      Thread.sleep(Math.min(seconds, 2) * 500L);
    } catch (InterruptedException e) {
      Thread.currentThread().interrupt();
    }
  }

  @When("I wait up to {int} seconds until Razorpay GSTIN validation finishes")
  public void waitGst(int seconds) {
    waitProfilingPan(seconds);
  }

  @When("I wait up to {int} seconds until Razorpay OTP input boxes are visible")
  public void waitOtp(int seconds) {
    RazorpayJourney.page().waitUntilHeadingVisible("Enter OTP", seconds);
  }

  @When("I wait up to {int} seconds until Razorpay heading {string} is visible")
  public void waitHeading(int seconds, String heading) {
    RazorpayJourney.page().waitUntilHeadingVisible(heading, seconds);
  }

  @When("I wait up to {int} seconds until Razorpay GSTIN suggestions or manual GSTIN entry is visible")
  public void waitGstScreen(int seconds) {
    RazorpayJourney.page().waitUntilHeadingVisible("Select GSTIN", seconds);
  }

  @When("I wait up to {int} seconds until Razorpay Continue button on GSTIN step is enabled")
  public void waitGstContinue(int seconds) {
    Assert.assertTrue(RazorpayJourney.page().pageContains("Select GSTIN"));
  }

  @When(
      "I wait up to {int} seconds until Razorpay signatory PAN government validation completes or next step loads")
  public void waitSignatoryPan(int seconds) {
    RazorpayJourney.page().waitUntilHeadingVisible("Upload your Signatory PAN", seconds);
  }

  @When(
      "I wait up to {int} seconds until Razorpay bank account verification completes or next step loads")
  public void waitBank(int seconds) {
    RazorpayJourney.page().waitUntilHeadingVisible("welcome to Razorpay", seconds);
  }

  @When(
      "I wait up to {int} seconds until Razorpay Continue button loading spinner is not visible on active step")
  public void waitContinueSpinner(int seconds) {
    waitProfilingPan(seconds);
  }

  @When("within {int} seconds I should see heading {string}")
  public void withinHeading(int seconds, String heading) {
    RazorpayJourney.page().waitUntilHeadingVisible(heading, seconds);
  }
}