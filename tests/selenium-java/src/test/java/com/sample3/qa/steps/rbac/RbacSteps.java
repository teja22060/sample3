package com.sample3.qa.steps.rbac;

import static com.sample3.qa.steps.support.StepSupport.webWait;

import io.cucumber.java.en.Then;
import org.openqa.selenium.By;
import org.openqa.selenium.support.ui.ExpectedConditions;

public class RbacSteps {

  @Then("the header should show role badge {string}")
  public void roleBadge(String role) {
    By badge =
        By.xpath("//header//span[contains(@class,'rounded') and contains(normalize-space(),'" + role + "')]");
    webWait().until(ExpectedConditions.visibilityOfElementLocated(badge));
  }

  @Then("I should see profile menu text containing {string}")
  public void profileText(String fragment) {
    webWait()
        .until(
            ExpectedConditions.visibilityOfElementLocated(
                By.xpath("//*[@role='menu']//*[contains(.,'" + fragment + "')]")));
  }

  @Then("I should see the {string} menu item")
  public void menuItemVisible(String text) {
    webWait()
        .until(
            ExpectedConditions.visibilityOfElementLocated(
                By.xpath("//*[@role='menuitem'][contains(normalize-space(),'" + text + "')]")));
  }
}