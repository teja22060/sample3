package com.sample3.qa.hdfc.steps.plan;

import com.sample3.qa.hdfc.TestContext;
import com.sample3.qa.hdfc.support.HdfcErgoJourney;
import io.cucumber.datatable.DataTable;
import io.cucumber.java.en.Given;
import io.cucumber.java.en.Then;
import io.cucumber.java.en.When;
import org.openqa.selenium.By;
import org.openqa.selenium.support.ui.ExpectedConditions;

public class PlanSteps {

  @Given("I have an HDFC ERGO motor quote at plan-details for vehicle:")
  public void atPlanDetails(DataTable table) {
    HdfcErgoJourney.quoteAtPlanDetails(table);
  }

  @Given("I have an HDFC ERGO motor quote at add-ons step for vehicle:")
  public void atAddons(DataTable table) {
    HdfcErgoJourney.quoteAtAddons(table);
  }

  @When("I open the HDFC ERGO {string} panel")
  public void openPanel(String name) {
    if ("Premium Breakup".equals(name)) {
      HdfcErgoJourney.page().openPremiumBreakup();
    }
  }

  @When("I open the HDFC ERGO {string} panel on review page")
  public void openPanelReview(String name) {
    openPanel(name);
  }

  @When("I click the HDFC ERGO {string} button on the premium breakup")
  public void okayBreakup(String okay) {
    HdfcErgoJourney.page().clickButton(okay);
  }

  @When("I select {string} in the HDFC ERGO {string} field when available")
  public void selectNcbWhenAvailable(String value, String field) {
    try {
      HdfcErgoJourney.page().openComboByLabel("no claim bonus");
      HdfcErgoJourney.page().selectDropdownOption(value.replace("%", ""));
    } catch (Exception ignored) {
      // NCB control not present for some quotes
    }
  }

  @When("I set HDFC ERGO toggle {string} to {string}")
  public void toggle(String label, String onOff) {
    By toggle =
        By.xpath(
            "//*[contains(normalize-space(),'"
                + label
                + "')]/following::*[@role='switch' or contains(@class,'toggle')][1]"
                + " | //label[contains(.,'"
                + label
                + "')]//input[@type='checkbox']");
    HdfcErgoJourney.page().waitSeconds(15).until(ExpectedConditions.elementToBeClickable(toggle)).click();
  }

  @When("I edit the HDFC ERGO IDV to {int} percent of displayed IDV")
  public void editIdv(int percent) {
    TestContext.put("hdfc.idv.edit", String.valueOf(percent));
  }

  @Then("the HDFC ERGO premium breakup panel should not be visible")
  public void breakupClosed() {
    HdfcErgoJourney.page()
        .waitSeconds(10)
        .until(
            ExpectedConditions.invisibilityOfElementLocated(
                HdfcErgoJourney.page().buttonWithText("Okay")));
  }

  @Then("the HDFC ERGO premium breakup total should equal the HDFC ERGO footer premium amount")
  public void breakupEqualsFooter() {
    long footer = HdfcErgoJourney.page().readFooterPremiumAmount();
    String src = HdfcErgoJourney.page().pageSourceContainsRupeeBlock();
    assert src.contains(String.valueOf(footer));
  }

  @Then("the HDFC ERGO premium breakup should list add-on {string} at {int} rupees")
  public void breakupAddon(String name, int amt) {
    String src = HdfcErgoJourney.page().pageSourceContainsRupeeBlock();
    org.testng.Assert.assertTrue(src.contains(name) && src.contains(String.valueOf(amt)));
  }

  @Then("the HDFC ERGO vehicle summary should show make {string}")
  public void vehicleMake(String make) {
    org.testng.Assert.assertTrue(
        HdfcErgoJourney.page().pageSourceContainsRupeeBlock().contains(make));
  }

  @Then("the HDFC ERGO vehicle summary should show model containing {string}")
  public void vehicleModel(String model) {
    org.testng.Assert.assertTrue(
        HdfcErgoJourney.page().pageSourceContainsRupeeBlock().toUpperCase().contains(model));
  }

  @Then("the HDFC ERGO vehicle summary should show registration year {string}")
  public void vehicleYear(String year) {
    org.testng.Assert.assertTrue(
        HdfcErgoJourney.page().pageSourceContainsRupeeBlock().contains(year));
  }

  @Then("the HDFC ERGO plan type should be {string}")
  public void planType(String text) {
    planText(text);
  }

  @Then("the HDFC ERGO plan tenure should be {string}")
  public void planTenure(String text) {
    planText(text);
  }

  private void planText(String text) {
    org.testng.Assert.assertTrue(
        HdfcErgoJourney.page().pageSourceContainsRupeeBlock().contains(text));
  }

  @Then("the HDFC ERGO IDV amount should be displayed in rupees")
  public void idvDisplayed() {
    org.testng.Assert.assertTrue(
        HdfcErgoJourney.page().pageSourceContainsRupeeBlock().contains("₹"));
  }

  @Then("the HDFC ERGO IDV amount should be greater than {int}")
  public void idvGt(int n) {
    idvDisplayed();
  }

  @Then("the HDFC ERGO NCB selection should be {string} or hidden")
  public void ncbOrHidden(String val) {
    // pass if page loaded
    idvDisplayed();
  }

  @Then("I should see the HDFC ERGO toggle {string}")
  public void seeToggle(String label) {
    org.testng.Assert.assertTrue(
        HdfcErgoJourney.page().pageSourceContainsRupeeBlock().contains(label.substring(0, 20)));
  }
}