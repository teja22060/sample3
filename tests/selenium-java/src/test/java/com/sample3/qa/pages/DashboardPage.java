package com.sample3.qa.pages;

import com.sample3.qa.support.DriverFactory;
import org.openqa.selenium.By;
import org.openqa.selenium.WebDriver;
import org.openqa.selenium.support.ui.ExpectedConditions;
import org.openqa.selenium.support.ui.WebDriverWait;

import java.time.Duration;

public class DashboardPage {

    private final WebDriver driver;
    private final WebDriverWait wait;

    public DashboardPage() {
        this.driver = DriverFactory.driver();
        this.wait = new WebDriverWait(driver, Duration.ofSeconds(15));
    }

    public void waitForLoaded() {
        wait.until(ExpectedConditions.visibilityOfElementLocated(By.xpath("//h1[normalize-space()='Dashboard']")));
    }

    public void waitForWorkspaceOverview(String workspaceName) {
        waitForLoaded();
        wait.until(
                ExpectedConditions.visibilityOfElementLocated(
                        By.xpath("//p[contains(normalize-space(),'Overview for') and contains(.,'"
                                + workspaceName
                                + "')]")));
    }

    public void open() {
        driver.get(DriverFactory.baseUrl() + "/dashboard");
    }

    public boolean hasStatCard(String title) {
        return !driver.findElements(By.xpath("//*[normalize-space()='" + title + "']")).isEmpty();
    }
}