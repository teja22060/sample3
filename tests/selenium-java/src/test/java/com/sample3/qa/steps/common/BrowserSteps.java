package com.sample3.qa.steps.common;

import static com.sample3.qa.steps.support.StepSupport.base;
import static com.sample3.qa.steps.support.StepSupport.navLink;
import static com.sample3.qa.steps.support.StepSupport.webWait;
import static org.testng.Assert.assertFalse;
import static org.testng.Assert.assertTrue;

import static com.sample3.qa.steps.support.StepSupport.driver;
import static com.sample3.qa.steps.support.StepSupport.heading;

import io.cucumber.java.en.Then;

public class BrowserSteps {

  @Then("the browser URL should be {string}")
  public void urlShouldBe(String path) {
    webWait().until(d -> base().pathOnly().equals(path) || base().pathOnly().startsWith(path + "/"));
    String actual = base().pathOnly();
    assertTrue(actual.equals(path) || actual.startsWith(path + "/"), "Expected " + path + " got " + actual);
  }

  @Then("I should see the heading {string}")
  public void seeHeading(String text) {
    webWait().until(org.openqa.selenium.support.ui.ExpectedConditions.visibilityOfElementLocated(heading(text)));
  }

  @Then("I should see page text {string}")
  public void pageText(String text) {
    webWait()
        .until(
            org.openqa.selenium.support.ui.ExpectedConditions.visibilityOfElementLocated(
                org.openqa.selenium.By.xpath("//*[contains(normalize-space(),'" + text + "')]")));
  }

  @Then("the navigation link {string} should be visible")
  public void navVisible(String link) {
    assertFalse(driver().findElements(navLink(link)).isEmpty(), "Expected nav link: " + link);
  }

  @Then("the navigation link {string} should not be visible")
  public void navNotVisible(String link) {
    assertTrue(driver().findElements(navLink(link)).isEmpty(), "Nav link should be hidden: " + link);
  }
}