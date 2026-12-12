package com.sample3.qa.steps.auth;

import static com.sample3.qa.steps.support.StepSupport.webWait;

import io.cucumber.java.en.When;
import org.openqa.selenium.By;
import org.openqa.selenium.support.ui.ExpectedConditions;

public class LogoutSteps {

  @When("I open the profile menu")
  public void openProfileMenu() {
    webWait().until(ExpectedConditions.elementToBeClickable(By.cssSelector("[aria-label='Profile menu']"))).click();
  }

  @When("I click the {string} menu item")
  public void clickMenuItem(String text) {
    By item = By.xpath("//*[@role='menuitem'][contains(normalize-space(),'" + text + "')]");
    webWait().until(ExpectedConditions.elementToBeClickable(item)).click();
  }
}