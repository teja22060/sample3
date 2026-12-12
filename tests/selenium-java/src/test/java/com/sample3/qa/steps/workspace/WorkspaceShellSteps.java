package com.sample3.qa.steps.workspace;

import static com.sample3.qa.steps.support.StepSupport.webWait;

import io.cucumber.java.en.Then;
import org.openqa.selenium.By;
import org.openqa.selenium.support.ui.ExpectedConditions;

public class WorkspaceShellSteps {

  @Then("the sidebar should show workspace name {string}")
  public void sidebarWorkspace(String name) {
    By sw =
        By.xpath(
            "//aside//button[contains(@class,'justify-between')]//span[contains(normalize-space(),'"
                + name
                + "')]");
    webWait().until(ExpectedConditions.visibilityOfElementLocated(sw));
  }

  @Then("I should see the button {string}")
  public void seeButton(String text) {
    webWait()
        .until(ExpectedConditions.visibilityOfElementLocated(By.xpath("//button[normalize-space()='" + text + "']")));
  }

  @Then("I should see the field label {string}")
  public void fieldLabel(String label) {
    webWait()
        .until(
            ExpectedConditions.visibilityOfElementLocated(
                By.xpath("//aside//label[contains(normalize-space(),'" + label + "')]")));
  }
}