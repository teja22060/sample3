package com.sample3.qa.razorpay.steps.common;

import static org.testng.Assert.assertTrue;

import com.sample3.qa.razorpay.TestContext;
import com.sample3.qa.razorpay.support.RazorpayJourney;
import io.cucumber.java.en.And;
import io.cucumber.java.en.Then;

public class UiAssertionSteps {

  @Then("I should see heading {string}")
  public void heading(String text) {
    assertTrue(RazorpayJourney.page().pageContains(text), "Expected heading: " + text);
  }

  @Then("I should see text containing {string}")
  public void textContaining(String fragment) {
    assertTrue(
        RazorpayJourney.page().pageContains(fragment), "Expected text containing: " + fragment);
  }

  @Then("the browser URL should contain {string}")
  public void urlContains(String fragment) {
    assertTrue(
        TestContext.driver().getCurrentUrl().contains(fragment),
        "URL expected to contain: " + fragment);
  }

  @Then("Razorpay should show text {string} within {int} seconds")
  public void textWithin(String text, int seconds) {
    RazorpayJourney.page().waitUntilHeadingVisible(text, seconds);
  }

  @Then("Razorpay should show text {string}")
  public void showText(String text) {
    assertTrue(RazorpayJourney.page().pageContains(text));
  }

  @Then("Razorpay should show processing modal from mock CKYC messages")
  public void ckycModals() {
    assertTrue(
        RazorpayJourney.page().isVisibleById("loader-processing")
            || RazorpayJourney.page().pageContains("Processing your request"));
  }

  @Then("Razorpay may show {string} on business documents")
  public void mayShow(String text) {
    // optional — pass whether visible or not
  }

  @Then("Razorpay onboarding may show subtype loading skeleton")
  public void maySkeleton() {
    // optional
  }

  @Then("Razorpay Continue button may show loading spinner")
  public void mayContinueLoading() {
    // optional
  }

  @Then("Razorpay dashboard should show Test Mode indicator")
  public void testMode() {
    assertTrue(RazorpayJourney.page().pageContains("Test Mode"));
  }

  @Then("Razorpay onboarding milestone sidebar should be visible")
  public void sidebar() {
    assertTrue(RazorpayJourney.page().pageContains("Onboarding: Razorpay Payments"));
  }

  @And("I should see link {string}")
  public void link(String label) {
    assertTrue(RazorpayJourney.page().pageContains(label));
  }
}