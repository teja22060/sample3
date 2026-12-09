package com.sample3.qa.pages;

import java.time.Duration;
import org.openqa.selenium.By;
import org.openqa.selenium.support.ui.ExpectedConditions;
import org.openqa.selenium.support.ui.WebDriverWait;

public class LoginPage extends BasePage {
  public void open() {
    driver().get(url("/login"));
  }

  public void signIn(String email, String password) {
    driver().findElement(By.id("email")).clear();
    driver().findElement(By.id("email")).sendKeys(email);
    driver().findElement(By.id("password")).clear();
    driver().findElement(By.id("password")).sendKeys(password);
    clickButton("Sign in");
    new WebDriverWait(driver(), Duration.ofSeconds(30))
        .until(d -> d.getCurrentUrl().contains("/dashboard"));
  }
}