package com.workspaceauth.steps;

import com.workspaceauth.support.TestContext;
import io.cucumber.java.en.Then;
import io.cucumber.java.en.When;
import org.openqa.selenium.By;
import org.openqa.selenium.interactions.Actions;
import org.openqa.selenium.support.ui.ExpectedConditions;
import org.openqa.selenium.support.ui.WebDriverWait;
import org.testng.Assert;

import java.time.Duration;

public class ChatSteps {

    @When("I start a new chat")
    public void startNewChat() {
        TestContext.driver().findElement(By.cssSelector("[data-testid='new-chat']")).click();
    }

    @Then("I should see chat composer")
    public void seeComposer() {
        Assert.assertFalse(TestContext.driver().findElements(By.cssSelector("[data-testid='chat-composer']")).isEmpty());
    }

    @When("I rename the active conversation to {string}")
    public void rename(String title) {
        var driver = TestContext.driver();
        var item = driver.findElement(By.cssSelector("[data-testid='conversation-item']"));
        new Actions(driver).moveToElement(item).perform();
        driver.findElement(By.xpath("//button[@aria-label='Rename']")).click();
        driver.findElement(By.xpath("//input[contains(@class,'h-7')]")).clear();
        driver.findElement(By.xpath("//input[contains(@class,'h-7')]")).sendKeys(title);
        driver.findElement(By.xpath("//button[@aria-label='Save title']")).click();
    }

    @Then("the conversation list should contain {string}")
    public void listContains(String title) {
        boolean found = !TestContext.driver().findElements(
                By.cssSelector("[data-conversation-title='" + title + "']")
        ).isEmpty();
        Assert.assertTrue(found, "Missing conversation title: " + title);
    }

    @When("I delete the active conversation")
    public void deleteConv() {
        var driver = TestContext.driver();
        var wait = new WebDriverWait(driver, Duration.ofSeconds(10));
        var item = driver.findElement(By.cssSelector("[data-testid='conversation-item']"));
        new Actions(driver).moveToElement(item).perform();
        driver.findElement(By.xpath("//button[@aria-label='Delete']")).click();
        wait.until(ExpectedConditions.alertIsPresent());
        driver.switchTo().alert().accept();
    }

    @Then("I should see chat empty state")
    public void emptyState() {
        Assert.assertFalse(TestContext.driver().findElements(By.cssSelector("[data-testid='chat-empty']")).isEmpty());
    }

    @When("I send chat message {string}")
    public void sendMessage(String msg) {
        TestContext.driver().findElement(By.cssSelector("[data-testid='chat-composer']")).sendKeys(msg);
        TestContext.driver().findElement(By.cssSelector("[data-testid='chat-send']")).click();
    }

    @Then("I should see assistant reply in chat")
    public void assistantReply() {
        new WebDriverWait(TestContext.driver(), Duration.ofSeconds(90))
                .until(ExpectedConditions.presenceOfElementLocated(By.cssSelector("[data-testid='assistant-reply']")));
    }
}