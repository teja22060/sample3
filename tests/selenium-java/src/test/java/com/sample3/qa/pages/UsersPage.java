package com.sample3.qa.pages;

import com.sample3.qa.support.DriverFactory;
import org.openqa.selenium.By;
import org.openqa.selenium.WebDriver;
import org.openqa.selenium.support.ui.ExpectedConditions;
import org.openqa.selenium.support.ui.WebDriverWait;

import java.time.Duration;

public class UsersPage {

    private final WebDriver driver;
    private final WebDriverWait wait;

    public UsersPage() {
        this.driver = DriverFactory.driver();
        this.wait = new WebDriverWait(driver, Duration.ofSeconds(15));
    }

    public void open() {
        driver.get(DriverFactory.baseUrl() + "/users");
    }

    public void waitForMembersTable() {
        wait.until(ExpectedConditions.visibilityOfElementLocated(By.xpath("//h1[normalize-space()='Users']")));
        wait.until(
                ExpectedConditions.visibilityOfElementLocated(
                        By.xpath("//*[normalize-space()='Workspace members']")));
    }

    public String currentPath() {
        var uri = java.net.URI.create(driver.getCurrentUrl());
        return uri.getPath();
    }
}