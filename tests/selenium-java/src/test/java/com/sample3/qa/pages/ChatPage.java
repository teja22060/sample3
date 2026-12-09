package com.sample3.qa.pages;

import com.sample3.qa.support.DriverFactory;
import org.openqa.selenium.By;
import org.openqa.selenium.WebDriver;
import org.openqa.selenium.support.ui.ExpectedConditions;
import org.openqa.selenium.support.ui.WebDriverWait;

import java.time.Duration;

public class ChatPage {

    private final WebDriver driver;
    private final WebDriverWait wait;

    public ChatPage() {
        this.driver = DriverFactory.driver();
        this.wait = new WebDriverWait(driver, Duration.ofSeconds(15));
    }

    public void open() {
        driver.get(DriverFactory.baseUrl() + "/chat");
    }

    public void waitForShell() {
        wait.until(ExpectedConditions.visibilityOfElementLocated(By.xpath("//button[normalize-space()='New chat']")));
    }
}