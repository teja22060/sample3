package com.sample3.qa.hdfc.steps.vehicle;

import com.sample3.qa.hdfc.support.HdfcErgoJourney;
import io.cucumber.java.en.Then;
import io.cucumber.java.en.When;

public class VehicleSteps {

  @When("I open the HDFC ERGO {string} dropdown")
  public void openDropdown(String field) {
    HdfcErgoJourney.page().openComboByLabel(field);
  }

  @When("I select {string} in the HDFC ERGO {string} field")
  public void selectInField(String value, String field) {
    HdfcErgoJourney.page().openComboByLabel(field);
    HdfcErgoJourney.page().selectDropdownOption(value);
  }

  @When("I type {string} in the HDFC ERGO {string} field")
  public void typeInField(String value, String field) {
    HdfcErgoJourney.page().typeInLabeledField(field, value);
  }

  @When("I select city {string} from HDFC ERGO registration city suggestions")
  public void selectCity(String city) {
    HdfcErgoJourney.page().selectCitySuggestion(city);
  }

  @Then("the HDFC ERGO city suggestions should include {string}")
  public void citySuggestion(String city) {
    HdfcErgoJourney.page()
        .waitSeconds(15)
        .until(
            org.openqa.selenium.support.ui.ExpectedConditions.visibilityOfElementLocated(
                org.openqa.selenium.By.xpath("//*[contains(normalize-space(),'" + city + "')]")));
  }

  @Then("the HDFC ERGO dropdown should include option {string}")
  public void dropdownHas(String option) {
    HdfcErgoJourney.page()
        .waitSeconds(15)
        .until(
            org.openqa.selenium.support.ui.ExpectedConditions.visibilityOfElementLocated(
                org.openqa.selenium.By.xpath(
                    "//*[self::li or self::div or @role='option'][contains(normalize-space(),'"
                        + option
                        + "')]")));
  }
}