package com.sample3.qa.steps;

import com.sample3.qa.TestContext;
import com.sample3.qa.support.ChatSupport;
import io.cucumber.java.en.Then;
import io.cucumber.java.en.When;
import java.time.Duration;
import org.openqa.selenium.By;
import org.openqa.selenium.WebDriver;
import org.openqa.selenium.WebElement;
import org.openqa.selenium.support.ui.ExpectedConditions;
import org.openqa.selenium.support.ui.WebDriverWait;

public class ChatSteps {
  private WebDriver driver() {
    return TestContext.driver;
  }

  @Then("I should see chat engine tab {string} selected")
  public void engineTabSelected(String label) {
    WebElement tab =
        driver().findElement(By.xpath("//button[@role='tab' and contains(.,'" + label + "')]"));
    boolean selected =
        "true".equals(tab.getAttribute("aria-selected"))
            || (tab.getDomAttribute("class") != null && tab.getDomAttribute("class").contains("shadow"));
    if (!selected) {
      throw new AssertionError("Expected tab selected: " + label);
    }
  }

  @When("I click the chat engine tab {string}")
  public void clickEngineTab(String label) {
    driver().findElement(By.xpath("//button[@role='tab' and contains(.,'" + label + "')]")).click();
  }

  @When("I send chat message {string}")
  public void sendMessage(String message) {
    WebElement area =
        new WebDriverWait(driver(), Duration.ofSeconds(15))
            .until(
                ExpectedConditions.visibilityOfElementLocated(
                    By.cssSelector("textarea[placeholder*='Message']")));
    area.clear();
    area.sendKeys(message);
    driver().findElement(By.cssSelector("button[aria-label='Send']")).click();
  }

  @Then("the chat should show an assistant reply containing {string}")
  public void replyContains(String snippet) {
    ChatSupport.waitForAssistantContaining(driver(), snippet);
  }

  @Then("the chat should show an assistant reply with non-empty text")
  public void replyNonEmpty() {
    ChatSupport.waitForNonEmptyAssistant(driver());
  }

  @Then("the chat should show at least one tool badge")
  public void toolBadge() {
    ChatSupport.waitForToolBadgeOrTimeHint(driver());
  }

  @Then("chat streaming should be complete")
  public void streamingComplete() {
    ChatSupport.waitForSendReady(driver());
  }

  @When("I delete the active conversation from the sidebar")
  public void deleteConversation() {
    driver()
        .findElement(By.cssSelector("aside button[aria-label='Delete']"))
        .click();
    driver().switchTo().alert().accept();
  }

  @Then("I should see chat empty state {string}")
  public void emptyState(String text) {
    new WebDriverWait(driver(), Duration.ofSeconds(15))
        .until(ExpectedConditions.textToBePresentInElementLocated(By.tagName("aside"), text));
  }
}