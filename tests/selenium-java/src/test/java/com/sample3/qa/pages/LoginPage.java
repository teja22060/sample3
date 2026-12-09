package com.sample3.qa.pages;

import com.sample3.qa.support.DriverFactory;
import org.openqa.selenium.By;
import org.openqa.selenium.WebDriver;

public class LoginPage {

    private final WebDriver driver;

    public LoginPage() {
        this.driver = DriverFactory.driver();
    }

    public void open() {
        driver.get(DriverFactory.baseUrl() + "/login");
    }

    public void signIn(String email, String password) {
        driver.findElement(By.id("email")).clear();
        driver.findElement(By.id("email")).sendKeys(email);
        driver.findElement(By.id("password")).clear();
        driver.findElement(By.id("password")).sendKeys(password);
        driver.findElement(By.xpath("//button[normalize-space()='Sign in' or contains(.,'Signing in')]"))
                .click();
    }
}