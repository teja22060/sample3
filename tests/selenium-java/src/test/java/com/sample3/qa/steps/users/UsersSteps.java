package com.sample3.qa.steps.users;

import static com.sample3.qa.steps.support.StepSupport.webWait;
import static org.testng.Assert.assertFalse;

import io.cucumber.java.en.Then;
import org.openqa.selenium.By;
import org.openqa.selenium.WebElement;
import org.openqa.selenium.support.ui.ExpectedConditions;

public class UsersSteps {

  @Then("I should see the button {string} for member {string}")
  public void seeButtonForMember(String btn, String email) {
    By loc = memberRowButton(email, btn);
    webWait().until(ExpectedConditions.visibilityOfElementLocated(loc));
  }

  @Then("the button {string} for member {string} should be disabled")
  public void buttonDisabledForMember(String btn, String email) {
    WebElement b = webWait().until(ExpectedConditions.presenceOfElementLocated(memberRowButton(email, btn)));
    assertFalse(b.isEnabled());
  }

  private static By memberRowButton(String email, String btn) {
    return By.xpath(
        "//tr[.//td[contains(.,'"
            + email
            + "')]]//button[contains(normalize-space(),'"
            + btn
            + "')]");
  }
}