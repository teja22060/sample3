package com.sample3.qa.steps.chat;

import static com.sample3.qa.steps.support.StepSupport.driver;
import static com.sample3.qa.steps.support.StepSupport.webWait;
import static org.testng.Assert.assertEquals;

import com.sample3.qa.support.ChatSupport;
import io.cucumber.java.en.Then;
import io.cucumber.java.en.When;
import org.openqa.selenium.By;
import org.openqa.selenium.WebElement;
import org.openqa.selenium.interactions.Actions;
import org.openqa.selenium.support.ui.ExpectedConditions;

public class ChatSteps {

  @When("I send chat message {string}")
  public void sendMessage(String message) {
    ChatSupport.composeAndSend(driver(), message);
  }

  @When("I click the chat engine tab {string}")
  public void clickEngineTab(String label) {
    webWait()
        .until(
            ExpectedConditions.elementToBeClickable(
                By.xpath("//button[@role='tab' and contains(normalize-space(),'" + label + "')]")))
        .click();
  }

  @When("I delete the active conversation from the sidebar")
  public void deleteActiveConversation() {
    WebElement active =
        webWait()
            .until(
                ExpectedConditions.presenceOfElementLocated(
                    By.xpath(
                        "//aside[contains(@class,'border-r')]//div[contains(@class,'bg-muted') and contains(@class,'font-medium')]")));
    new Actions(driver()).moveToElement(active).perform();
    webWait().until(ExpectedConditions.elementToBeClickable(By.cssSelector("[aria-label='Delete']"))).click();
    webWait().until(ExpectedConditions.alertIsPresent());
    driver().switchTo().alert().accept();
  }

  @Then("I should see chat engine tab {string} selected")
  public void engineTabSelected(String label) {
    WebElement tab =
        webWait()
            .until(
                ExpectedConditions.presenceOfElementLocated(
                    By.xpath("//button[@role='tab' and contains(normalize-space(),'" + label + "')]")));
    assertEquals(tab.getAttribute("aria-selected"), "true");
  }

  @Then("the chat should show an assistant reply with non-empty text")
  public void assistantReply() {
    ChatSupport.waitForNonEmptyAssistant(driver());
  }

  @Then("chat streaming should be complete")
  public void streamingDone() {
    ChatSupport.waitForStreamingComplete(driver());
  }

  @Then("the chat should show at least one tool badge")
  public void toolBadge() {
    ChatSupport.waitForToolBadge(driver());
  }

  @Then("I should see chat empty state {string}")
  public void emptyState(String text) {
    webWait()
        .until(
            ExpectedConditions.visibilityOfElementLocated(
                By.xpath("//aside[contains(@class,'border-r')]//p[contains(normalize-space(),'" + text + "')]")));
  }
}