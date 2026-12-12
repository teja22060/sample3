package com.sample3.qa.steps.auth;

import static com.sample3.qa.steps.support.StepSupport.base;
import static com.sample3.qa.steps.support.StepSupport.webWait;
import static org.testng.Assert.assertFalse;
import static org.testng.Assert.assertNotNull;
import static org.testng.Assert.assertTrue;

import com.sample3.qa.TestContext;
import io.cucumber.java.en.Given;
import io.cucumber.java.en.Then;
import io.cucumber.java.en.When;
import org.openqa.selenium.By;
import org.openqa.selenium.support.ui.ExpectedConditions;

public class AuthSteps {

  @Given("I am on {string} with no active session")
  public void onPathNoSession(String path) {
    base().clearSession();
    base().openPath(path);
    if (path.contains("login")) {
      base().setField("Email", "");
      base().setField("Password", "");
    }
  }

  @Given("I have a unique test email saved as {string}")
  public void uniqueEmail(String varName) {
    TestContext.put(varName, "qa." + System.currentTimeMillis() + "@example.com");
  }

  @When("I enter {string} in the {string} field")
  public void enterInField(String value, String label) {
    base().setField(label, value);
  }

  @When("I enter the stored email in the {string} field")
  public void enterStoredEmail(String label) {
    String email = TestContext.get("newUserEmail");
    assertNotNull(email, "newUserEmail not set");
    base().setField(label, email);
  }

  @When("I click the {string} button")
  public void clickButton(String text) {
    if ("New chat".equals(text)) {
      webWait()
          .until(
              ExpectedConditions.elementToBeClickable(
                  By.xpath(
                      "//aside[contains(@class,'border-r')]//button[contains(normalize-space(),'New chat')]")))
          .click();
      webWait()
          .until(
              ExpectedConditions.elementToBeClickable(
                  org.openqa.selenium.By.cssSelector("textarea[placeholder*='Message']")));
      return;
    }
    base().clickButtonWithText(text);
  }

  @When("I follow the link {string}")
  public void followLink(String text) {
    webWait().until(ExpectedConditions.elementToBeClickable(By.linkText(text))).click();
  }

  @Then("I should see an error message containing {string}")
  public void errorContaining(String fragment) {
    webWait()
        .until(
            ExpectedConditions.visibilityOfElementLocated(
                By.xpath("//*[contains(@class,'text-destructive') and contains(.,'" + fragment + "')]")));
  }

  @Then("local storage should contain key {string} with a non-empty value")
  public void localStorageHasToken(String key) {
    String v = base().localStorage(key);
    assertNotNull(v);
    assertFalse(v.isBlank());
  }

  @Then("local storage should not contain key {string}")
  public void localStorageMissing(String key) {
    String v = base().localStorage(key);
    assertTrue(v == null || v.isBlank());
  }
}