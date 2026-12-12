package com.sample3.qa.steps.common;

import static com.sample3.qa.steps.support.StepSupport.driver;
import static com.sample3.qa.steps.support.StepSupport.webWait;

import com.sample3.qa.TestContext;
import com.sample3.qa.support.ApiClient;
import com.sample3.qa.support.ChatSupport;
import io.cucumber.java.en.Given;

public class BackgroundSteps {

  @Given("the API and UI are available")
  public void apiUiAvailable() {
    ApiClient.waitForHealth(30);
    driver().get(TestContext.baseUrl() + "/login");
    webWait().until(d -> d.getTitle() != null && !d.getTitle().isBlank());
  }

  @Given("the database is seeded with workspace {string}")
  public void seededWorkspace(String name) {
    ApiClient.assertSeededWorkspace(name);
  }

  @Given("OpenAI is configured on the server")
  public void openAiConfigured() {
    ChatSupport.requireOpenAi();
  }
}