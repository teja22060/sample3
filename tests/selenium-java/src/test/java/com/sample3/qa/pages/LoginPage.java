package com.sample3.qa.pages;

import org.openqa.selenium.WebDriver;

public class LoginPage extends BasePage {
  public LoginPage(WebDriver driver) {
    super(driver);
  }

  public void login(String email, String password) {
    setField("Email", email);
    setField("Password", password);
    clickButtonWithText("Sign in");
    wait.until(d -> pathOnly().startsWith("/dashboard"));
  }
}