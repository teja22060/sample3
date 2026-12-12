package com.sample3.qa.steps.common;

import static com.sample3.qa.steps.support.StepSupport.base;
import static com.sample3.qa.steps.support.StepSupport.driver;

import com.sample3.qa.TestContext;
import com.sample3.qa.pages.LoginPage;
import io.cucumber.java.en.Given;

public class SessionSteps {

  @Given("I am logged in as {string} with password {string}")
  public void loggedIn(String email, String password) {
    base().clearSession();
    base().openPath("/login");
    new LoginPage(driver()).login(email, password);
  }
}