package com.sample3.qa.steps;

import static org.assertj.core.api.Assertions.assertThat;

import com.sample3.qa.pages.DashboardPage;
import io.cucumber.java.en.Then;
import io.cucumber.java.en.When;

public class DashboardSteps {

  private final DashboardPage dashboardPage = new DashboardPage();

  @When("I open the dashboard page in the browser")
  public void openDashboard() {
    dashboardPage.open();
    dashboardPage.waitForLoaded();
  }

  @Then("I should see dashboard stat {string}")
  public void shouldSeeStat(String title) {
    dashboardPage.waitForLoaded();
    assertThat(dashboardPage.hasStatCard(title)).isTrue();
  }
}