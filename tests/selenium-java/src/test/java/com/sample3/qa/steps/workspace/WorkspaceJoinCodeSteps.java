package com.sample3.qa.steps.workspace;

import static com.sample3.qa.steps.support.StepSupport.joinCodeMainInput;
import static com.sample3.qa.steps.support.StepSupport.webWait;
import static org.testng.Assert.assertFalse;
import static org.testng.Assert.assertNotNull;
import static org.testng.Assert.assertTrue;

import com.sample3.qa.TestContext;
import io.cucumber.java.en.Then;
import io.cucumber.java.en.When;
import org.openqa.selenium.WebElement;
import org.openqa.selenium.support.ui.ExpectedConditions;

public class WorkspaceJoinCodeSteps {

  @When("I capture the workspace join code value")
  public void captureJoinCode() {
    WebElement input = webWait().until(ExpectedConditions.visibilityOfElementLocated(joinCodeMainInput()));
    TestContext.put("capturedJoinCode", input.getAttribute("value"));
  }

  @Then("I should see the join code input with a value length at least {int}")
  public void joinCodeLength(int min) {
    WebElement input = webWait().until(ExpectedConditions.visibilityOfElementLocated(joinCodeMainInput()));
    assertTrue(input.getAttribute("value").length() >= min);
  }

  @Then("the workspace join code value should differ from captured")
  public void joinCodeChanged() {
    WebElement input = webWait().until(ExpectedConditions.visibilityOfElementLocated(joinCodeMainInput()));
    String captured = TestContext.get("capturedJoinCode");
    assertNotNull(captured);
    assertFalse(captured.equals(input.getAttribute("value")));
  }
}