package com.sample3.qa.steps;

import com.sample3.qa.pages.DashboardPage;
import com.sample3.qa.support.DriverFactory;
import io.cucumber.java.en.Given;
import io.cucumber.java.en.When;
import java.time.Instant;
import org.openqa.selenium.By;
import org.openqa.selenium.WebDriver;

public class WorkspaceSteps {

  private final WebDriver driver = DriverFactory.driver();
  private final DashboardPage dashboardPage = new DashboardPage();

  @Given("I register a unique user with workspace {string}")
  public void registerUniqueUser(String workspaceName) {
    String stamp = String.valueOf(Instant.now().toEpochMilli());
    driver.get(DriverFactory.baseUrl() + "/register");
    driver.findElement(By.id("full_name")).sendKeys("QA User " + stamp);
    driver.findElement(By.id("email")).sendKeys("qa." + stamp + "@example.com");
    driver.findElement(By.id("password")).sendKeys("Test@1234");
    driver.findElement(By.id("workspace")).sendKeys(workspaceName);
    driver.findElement(By.xpath("//button[normalize-space()='Create account' or contains(.,'Creating')]"))
        .click();
    dashboardPage.waitForLoaded();
  }

  @When("I join workspace with code {string}")
  public void joinWorkspace(String code) {
    driver.findElement(By.xpath("//input[@placeholder='ABCDEF12']")).clear();
    driver.findElement(By.xpath("//input[@placeholder='ABCDEF12']")).sendKeys(code);
    driver.findElement(By.xpath("//button[normalize-space()='Join workspace']")).click();
    dashboardPage.waitForWorkspaceOverview("Acme Inc");
  }
}