package com.sample3.qa.steps.common;

import static com.sample3.qa.steps.support.StepSupport.base;
import static com.sample3.qa.steps.support.StepSupport.webWait;

import io.cucumber.java.en.When;

public class NavigationSteps {

  @When("I open {string}")
  public void openPath(String path) {
    base().openPath(path);
    webWait().until(d -> d.getCurrentUrl().contains(path.replace("\"", "")));
  }

  @When("I navigate to {string}")
  public void navigateTo(String path) {
    base().openPath(path);
  }
}