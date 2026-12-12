package com.sample3.qa.steps.dashboard;

import static com.sample3.qa.steps.support.StepSupport.webWait;
import static org.testng.Assert.assertTrue;

import io.cucumber.java.en.Then;
import org.openqa.selenium.By;
import org.openqa.selenium.WebElement;
import org.openqa.selenium.support.ui.ExpectedConditions;

public class DashboardSteps {

  @Then("I should see the stat card {string}")
  public void statCard(String title) {
    webWait()
        .until(ExpectedConditions.visibilityOfElementLocated(By.xpath("//*[normalize-space()='" + title + "']")));
  }

  @Then("I should see the table section {string}")
  public void tableSection(String title) {
    webWait()
        .until(ExpectedConditions.visibilityOfElementLocated(By.xpath("//*[normalize-space()='" + title + "']")));
  }

  @Then("the stat card {string} should show a value greater than {string}")
  public void statGreater(String title, String min) {
    By value =
        By.xpath(
            "//*[normalize-space()='"
                + title
                + "']/ancestor::div[contains(@class,'pb-2') or contains(@class,'Card')]"
                + "//div[contains(@class,'text-2xl')]");
    WebElement el = webWait().until(ExpectedConditions.visibilityOfElementLocated(value));
    assertTrue(Integer.parseInt(el.getText().trim()) > Integer.parseInt(min));
  }

  @Then("I should see table cell containing {string}")
  public void tableCell(String text) {
    webWait().until(ExpectedConditions.visibilityOfElementLocated(By.xpath("//td[contains(.,'" + text + "')]")));
  }

  @Then("I should see the table column {string}")
  public void tableColumn(String col) {
    webWait().until(ExpectedConditions.visibilityOfElementLocated(By.xpath("//th[normalize-space()='" + col + "']")));
  }
}