package com.sample3.qa.steps.workspaces;

import static com.sample3.qa.steps.support.StepSupport.driver;
import static com.sample3.qa.steps.support.StepSupport.joinCodeSidebarInput;
import static com.sample3.qa.steps.support.StepSupport.webWait;
import static org.testng.Assert.assertNotNull;
import static org.testng.Assert.assertTrue;

import com.sample3.qa.TestContext;
import com.sample3.qa.support.ApiClient;
import io.cucumber.java.en.Given;
import io.cucumber.java.en.Then;
import io.cucumber.java.en.When;
import java.util.List;
import org.openqa.selenium.By;
import org.openqa.selenium.WebElement;
import org.openqa.selenium.support.ui.ExpectedConditions;

public class WorkspacesJoinSteps {

  @Given("a join code for workspace {string} is known")
  public void joinCodeKnown(String workspaceName) {
    TestContext.put("knownJoinCode", ApiClient.joinCodeForWorkspace(workspaceName));
  }

  @When("I enter join code {string} in the join with code field")
  public void enterJoinCode(String code) {
    WebElement input = webWait().until(ExpectedConditions.visibilityOfElementLocated(joinCodeSidebarInput()));
    input.clear();
    input.sendKeys(code);
  }

  @When("I enter the known join code in the join with code field")
  public void enterKnownJoinCode() {
    String code = TestContext.get("knownJoinCode");
    assertNotNull(code);
    enterJoinCode(code);
  }

  @Then("I should see sidebar error containing {string}")
  public void sidebarError(String fragment) {
    webWait()
        .until(
            ExpectedConditions.visibilityOfElementLocated(
                By.xpath("//aside//*[contains(@class,'text-destructive') and contains(.,'" + fragment + "')]")));
  }

  @Then("the sidebar should not show error message {string}")
  public void sidebarNoError(String msg) {
    List<WebElement> errs =
        driver()
            .findElements(
                By.xpath("//aside//*[contains(@class,'text-destructive') and contains(.,'" + msg + "')]"));
    assertTrue(errs.isEmpty());
  }
}