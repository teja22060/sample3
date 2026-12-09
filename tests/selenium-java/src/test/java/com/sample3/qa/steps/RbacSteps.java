package com.sample3.qa.steps;

import static org.assertj.core.api.Assertions.assertThat;

import com.sample3.qa.pages.DashboardPage;
import com.sample3.qa.pages.UsersPage;
import com.sample3.qa.support.DriverFactory;
import io.cucumber.java.en.Then;
import io.cucumber.java.en.When;
import java.time.Duration;
import org.openqa.selenium.support.ui.ExpectedCondition;
import org.openqa.selenium.support.ui.WebDriverWait;

public class RbacSteps {

  private final UsersPage usersPage = new UsersPage();
  private final DashboardPage dashboardPage = new DashboardPage();

  @When("I open the users page in the browser")
  public void openUsersPage() {
    usersPage.open();
  }

  @Then("I should be on the dashboard page")
  public void shouldBeOnDashboard() {
    WebDriverWait wait = new WebDriverWait(DriverFactory.driver(), Duration.ofSeconds(15));
    wait.until((ExpectedCondition<Boolean>) d -> usersPage.currentPath().equals("/dashboard"));
    dashboardPage.waitForLoaded();
    assertThat(usersPage.currentPath()).isEqualTo("/dashboard");
  }

  @Then("I should see the workspace members table")
  public void shouldSeeMembersTable() {
    usersPage.waitForMembersTable();
  }
}