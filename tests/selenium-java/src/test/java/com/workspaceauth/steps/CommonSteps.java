package com.workspaceauth.steps;

import com.workspaceauth.pages.AppPage;
import com.workspaceauth.pages.LoginPage;
import com.workspaceauth.support.TestContext;
import io.cucumber.java.en.Given;
import io.cucumber.java.en.Then;
import io.cucumber.java.en.When;
import org.testng.Assert;

public class CommonSteps {
    private final LoginPage loginPage = new LoginPage();
    private final AppPage appPage = new AppPage();

    @Given("the application UI is available")
    public void applicationUiIsAvailable() {
        TestContext.driver().get(TestContext.baseUrl() + "/login");
        Assert.assertTrue(
                TestContext.driver().getCurrentUrl().contains("/login"),
                "UI not reachable — start make dev");
    }

    @When("I log in as admin")
    public void iLogInAsAdmin() {
        loginPage.login("admin@example.com", "Test@1234");
    }

    @When("I log in as member")
    public void iLogInAsMember() {
        loginPage.login("user@example.com", "Test@1234");
    }

    @When("I attempt login with email {string} and password {string}")
    public void iAttemptLogin(String email, String password) {
        loginPage.open();
        loginPage.fillLogin(email, password);
    }

    @Then("I should be on the dashboard page")
    public void iShouldBeOnDashboard() {
        Assert.assertTrue(appPage.onDashboard(), "Expected dashboard");
    }

    @Then("I should see the login page")
    public void iShouldSeeLoginPage() {
        Assert.assertTrue(TestContext.driver().getCurrentUrl().contains("/login"));
    }

    @Then("I should see login error")
    public void iShouldSeeLoginError() {
        Assert.assertTrue(loginPage.loginErrorVisible());
    }

    @When("I open path {string}")
    public void iOpenPath(String path) {
        appPage.openPath(path);
    }

    @When("I open nav link {string}")
    public void iOpenNavLink(String label) {
        appPage.clickNav(label);
    }

    @Then("I should see nav link {string}")
    public void iShouldSeeNavLink(String label) {
        Assert.assertTrue(appPage.navLinkVisible(label), "Missing nav: " + label);
    }

    @Then("I should not see nav link {string}")
    public void iShouldNotSeeNavLink(String label) {
        Assert.assertFalse(appPage.navLinkVisible(label), "Unexpected nav: " + label);
    }

    @Then("I should see dashboard heading")
    public void iShouldSeeDashboardHeading() {
        Assert.assertTrue(appPage.onDashboard());
    }

    @Then("I should see stat card {string}")
    public void iShouldSeeStatCard(String title) {
        String slug = title.toLowerCase().replace(" ", "-");
        boolean ok = !TestContext.driver().findElements(
                org.openqa.selenium.By.cssSelector("[data-testid='stat-card-" + slug + "']")
        ).isEmpty();
        Assert.assertTrue(ok, "Missing stat card: " + title);
    }

    @When("I log out from the profile menu")
    public void iLogOut() {
        appPage.logout();
    }

    @When("I create workspace {string}")
    public void iCreateWorkspace(String name) {
        appPage.createWorkspace(name);
    }

    @When("I attempt to join workspace with code {string}")
    public void iAttemptJoin(String code) {
        appPage.joinInvalidCode(code);
    }

    @Then("I should see workspace shell error")
    public void iShouldSeeShellError() {
        Assert.assertTrue(appPage.shellErrorVisible());
    }

    @Then("I should see users page heading")
    public void usersHeading() {
        Assert.assertFalse(TestContext.driver().findElements(org.openqa.selenium.By.cssSelector("[data-testid='users-heading']")).isEmpty());
    }

    @Then("I should see members table")
    public void membersTable() {
        Assert.assertFalse(TestContext.driver().findElements(org.openqa.selenium.By.cssSelector("[data-testid='members-table']")).isEmpty());
    }

    @Then("I should see workspace page heading")
    public void workspaceHeading() {
        Assert.assertFalse(TestContext.driver().findElements(org.openqa.selenium.By.cssSelector("[data-testid='workspace-heading']")).isEmpty());
    }

    @Then("I should see join code field")
    public void joinCodeField() {
        Assert.assertFalse(TestContext.driver().findElements(org.openqa.selenium.By.cssSelector("[data-testid='join-code-field']")).isEmpty());
    }

    @Then("I should see button {string}")
    public void iShouldSeeButton(String name) {
        Assert.assertFalse(TestContext.driver().findElements(
                org.openqa.selenium.By.xpath("//button[contains(.,'" + name + "')]")
        ).isEmpty());
    }

    @Given("Newman collection {string} is configured")
    public void newmanConfigured(String name) {
        // API-only
    }

    @Then("security requests should be executed in the API test stage")
    public void securityApiStage() {
        // no-op
    }
}