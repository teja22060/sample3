package com.sample3.qa.steps.workspaces;

import static com.sample3.qa.steps.support.StepSupport.driver;
import static com.sample3.qa.steps.support.StepSupport.webWait;

import io.cucumber.java.en.Then;
import io.cucumber.java.en.When;
import org.openqa.selenium.By;
import org.openqa.selenium.Keys;
import org.openqa.selenium.WebElement;
import org.openqa.selenium.support.ui.ExpectedConditions;

public class WorkspacesCreateSteps {

  @When("I enter {string} in the quick create workspace field")
  public void quickCreate(String name) {
    WebElement input =
        webWait()
            .until(
                ExpectedConditions.visibilityOfElementLocated(
                    By.xpath("//aside//input[@placeholder='New workspace']")));
    input.clear();
    input.sendKeys(name);
  }

  @When("I click the create workspace button")
  public void clickCreateWorkspace() {
    By createBtn = By.cssSelector("aside [aria-label='Create workspace']");
    By nameInput = By.xpath("//aside//input[@placeholder='New workspace']");
    String typedName =
        driver().findElement(nameInput).getAttribute("value").trim();

    webWait().until(ExpectedConditions.elementToBeClickable(createBtn)).click();
    // Wait for quick-create API + membership refresh (button re-enabled).
    webWait().until(ExpectedConditions.elementToBeClickable(createBtn));
    if (!typedName.isEmpty()) {
      webWait().until(d -> d.findElement(nameInput).getAttribute("value").isEmpty());
      By activeWs =
          By.xpath(
              "//aside//*[@data-slot='dropdown-menu-trigger']//span[contains(normalize-space(),'"
                  + typedName
                  + "')]");
      webWait().until(ExpectedConditions.visibilityOfElementLocated(activeWs));
    }
  }

  @Then("the workspace switcher should include {string} and {string}")
  public void switcherIncludesTwo(String first, String second) {
    openSwitcherAndAssertContains(first);
    assertSwitcherMenuContains(second);
    closeWorkspaceSwitcher();
  }

  @Then("the workspace switcher should include {string}")
  public void switcherIncludes(String name) {
    openSwitcherAndAssertContains(name);
    closeWorkspaceSwitcher();
  }

  private void openSwitcherAndAssertContains(String name) {
    By trigger = By.cssSelector("aside [data-slot='dropdown-menu-trigger']");
    driver().findElement(By.tagName("body")).sendKeys(Keys.ESCAPE);
    webWait().until(ExpectedConditions.attributeToBe(trigger, "aria-expanded", "false"));
    webWait().until(ExpectedConditions.elementToBeClickable(trigger)).click();
    webWait().until(ExpectedConditions.visibilityOfElementLocated(menuLocator()));
    assertSwitcherMenuContains(name);
  }

  private void assertSwitcherMenuContains(String name) {
    By item = menuItem(name);
    webWait().until(ExpectedConditions.visibilityOfElementLocated(item));
  }

  private void closeWorkspaceSwitcher() {
    By trigger = By.cssSelector("aside [data-slot='dropdown-menu-trigger']");
    driver().findElement(By.tagName("body")).sendKeys(Keys.ESCAPE);
    webWait().until(ExpectedConditions.attributeToBe(trigger, "aria-expanded", "false"));
  }

  private static By menuLocator() {
    return By.cssSelector("[data-slot='dropdown-menu-content']");
  }

  private static By menuItem(String name) {
    return By.xpath(
        "//*[@data-slot='dropdown-menu-content']//*[@data-slot='dropdown-menu-item']//span[contains(normalize-space(),'"
            + name
            + "')]");
  }
}