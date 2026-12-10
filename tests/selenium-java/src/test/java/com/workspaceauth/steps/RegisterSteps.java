package com.workspaceauth.steps;

import com.workspaceauth.support.TestContext;
import io.cucumber.java.en.Then;
import io.cucumber.java.en.When;
import org.openqa.selenium.By;
import org.openqa.selenium.support.ui.ExpectedConditions;
import org.openqa.selenium.support.ui.WebDriverWait;
import org.testng.Assert;

import java.time.Duration;

public class RegisterSteps {

    @When("I register with unique email and workspace {string}")
    public void registerUnique(String workspace) {
        var driver = TestContext.driver();
        driver.get(TestContext.baseUrl() + "/register");
        driver.findElement(By.cssSelector("[data-testid='register-full-name']")).sendKeys("QA User");
        driver.findElement(By.cssSelector("[data-testid='register-email']")).sendKeys("qa_" + System.currentTimeMillis() + "@example.com");
        driver.findElement(By.cssSelector("[data-testid='register-password']")).sendKeys("Test@1234");
        driver.findElement(By.cssSelector("[data-testid='register-workspace']")).sendKeys(workspace);
        driver.findElement(By.cssSelector("[data-testid='register-submit']")).click();
        new WebDriverWait(driver, Duration.ofSeconds(20)).until(ExpectedConditions.urlContains("/dashboard"));
    }

    @When("I register with email {string} and password {string} and name {string}")
    public void registerDup(String email, String password, String name) {
        var driver = TestContext.driver();
        driver.get(TestContext.baseUrl() + "/register");
        driver.findElement(By.cssSelector("[data-testid='register-full-name']")).sendKeys(name);
        driver.findElement(By.cssSelector("[data-testid='register-email']")).sendKeys(email);
        driver.findElement(By.cssSelector("[data-testid='register-password']")).sendKeys(password);
        driver.findElement(By.cssSelector("[data-testid='register-submit']")).click();
    }

    @Then("I should see register error")
    public void registerError() {
        Assert.assertFalse(TestContext.driver().findElements(By.cssSelector("[data-testid='register-error']")).isEmpty());
    }
}