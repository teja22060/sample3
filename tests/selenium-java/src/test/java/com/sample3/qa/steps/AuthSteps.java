package com.sample3.qa.steps;

import com.sample3.qa.pages.DashboardPage;
import com.sample3.qa.pages.LoginPage;
import io.cucumber.java.en.Given;
import io.cucumber.java.en.Then;
import io.cucumber.java.en.When;

public class AuthSteps {

  private final LoginPage loginPage = new LoginPage();
  private final DashboardPage dashboardPage = new DashboardPage();

  @Given("I am on the login page")
  public void iAmOnTheLoginPage() {
    loginPage.open();
  }

  @When("I sign in as {string} with password {string}")
  public void iSignIn(String email, String password) {
    loginPage.signIn(email, password);
  }

  @Given("I am signed in as admin on the UI")
  public void signedInAsAdmin() {
    loginPage.open();
    loginPage.signIn("admin@example.com", "Test@1234");
    dashboardPage.waitForLoaded();
  }

  @Given("I am signed in as member on the UI")
  public void signedInAsMember() {
    loginPage.open();
    loginPage.signIn("user@example.com", "Test@1234");
    dashboardPage.waitForLoaded();
  }

  @Then("I should see the dashboard for workspace {string}")
  public void iShouldSeeDashboardForWorkspace(String workspaceName) {
    dashboardPage.waitForWorkspaceOverview(workspaceName);
  }
}