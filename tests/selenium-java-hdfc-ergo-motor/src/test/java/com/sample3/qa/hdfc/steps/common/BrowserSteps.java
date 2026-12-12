package com.sample3.qa.hdfc.steps.common;

import static org.testng.Assert.assertFalse;
import static org.testng.Assert.assertTrue;

import com.sample3.qa.hdfc.support.HdfcErgoJourney;
import io.cucumber.java.en.Then;
import io.cucumber.java.en.When;

public class BrowserSteps {

  @Then("the browser URL should contain {string}")
  public void urlContains(String fragment) {
    String url = HdfcErgoJourney.page().currentUrl();
    assertTrue(url.contains(fragment), "Expected URL containing " + fragment + " got " + url);
  }

  @Then("the browser URL should match HDFC ERGO quote path {string}")
  public void urlMatchesQuotePath(String regex) {
    String url = HdfcErgoJourney.page().currentUrl();
    assertTrue(url.matches(".*(" + regex + ").*"), "URL " + url + " did not match " + regex);
  }

  @Then("the browser URL should contain HDFC ERGO post-details path {string}")
  public void urlPostDetails(String regex) {
    String url = HdfcErgoJourney.page().currentUrl();
    assertTrue(url.matches(".*(" + regex + ").*"), "URL " + url);
  }

  @When("I navigate back to the HDFC ERGO motor home page")
  public void navHome() {
    HdfcErgoJourney.homeNoSession();
  }

  @When("I open HDFC ERGO path {string}")
  public void openPath(String path) {
    HdfcErgoJourney.page().openPath(path);
  }
}