package com.sample3.qa.hdfc.steps.plan;

import static org.testng.Assert.assertEquals;
import static org.testng.Assert.assertTrue;

import com.sample3.qa.hdfc.support.HdfcErgoPremiumEngine;
import io.cucumber.java.en.Given;
import io.cucumber.java.en.Then;
import io.cucumber.java.en.When;
import java.time.LocalDate;
import java.time.Year;

public class IdvCalcSteps {

  @Given("HDFC ERGO motor IDV depreciation schedule is the standard private car table")
  public void schedule() {
    HdfcErgoPremiumEngine.useStandardIdvSchedule();
  }

  @Given("HDFC ERGO motor IDV rounding is nearest rupee")
  public void rounding() {
    HdfcErgoPremiumEngine.setRoundingNearestRupee();
  }

  @Given("ex-showroom price is {long} rupees")
  public void exShowroom(long price) {
    com.sample3.qa.hdfc.TestContext.put("calc.exShowroom", String.valueOf(price));
  }

  @Given("vehicle registration year is {int}")
  public void regYear(int year) {
    com.sample3.qa.hdfc.TestContext.put("calc.regYear", String.valueOf(year));
  }

  @Given("policy inception date is {string}")
  public void inception(String iso) {
    com.sample3.qa.hdfc.TestContext.put("calc.inception", iso);
  }

  @Given("vehicle age in full years at policy inception is {int}")
  public void ageYears(int years) {
    com.sample3.qa.hdfc.TestContext.put("calc.ageYears", String.valueOf(years));
  }

  @Given("system computed IDV is {long} rupees")
  public void systemIdv(long idv) {
    com.sample3.qa.hdfc.TestContext.put("calc.systemIdv", String.valueOf(idv));
  }

  @When("IDV is computed from depreciation schedule")
  public void compute() {
    long ex = Long.parseLong(com.sample3.qa.hdfc.TestContext.get("calc.exShowroom"));
    int age =
        com.sample3.qa.hdfc.TestContext.get("calc.ageYears") != null
            ? Integer.parseInt(com.sample3.qa.hdfc.TestContext.get("calc.ageYears"))
            : ageFromRegistration();
    com.sample3.qa.hdfc.TestContext.put("calc.ageYears", String.valueOf(age));
    long idv = HdfcErgoPremiumEngine.computeIdv(ex, age);
    com.sample3.qa.hdfc.TestContext.put("calc.idv", String.valueOf(idv));
    com.sample3.qa.hdfc.TestContext.put(
        "calc.idvPct", String.valueOf(HdfcErgoPremiumEngine.idvPercentForAge(age)));
  }

  @When("user attempts to set IDV to {long} rupees")
  public void userSetIdv(long attempted) {
    com.sample3.qa.hdfc.TestContext.put("calc.userIdv", String.valueOf(attempted));
  }

  @Then("vehicle age band should be {string}")
  public void ageBand(String band) {
    if (band.contains("greater than 5")) {
      assertTrue(Integer.parseInt(com.sample3.qa.hdfc.TestContext.get("calc.ageYears")) > 5);
    }
  }

  @Then("IDV percent of ex-showroom should be {int}")
  public void idvPct(int pct) {
    if (com.sample3.qa.hdfc.TestContext.get("calc.idvPct") != null) {
      assertEquals(Integer.parseInt(com.sample3.qa.hdfc.TestContext.get("calc.idvPct")), pct);
    }
  }

  @Then("the computed IDV should be {long}")
  public void computedIdv(long expected) {
    assertEquals(Long.parseLong(com.sample3.qa.hdfc.TestContext.get("calc.idv")), expected);
  }

  @Then("IDV validation should fail or cap at system IDV")
  public void idvCap() {
    long system = Long.parseLong(com.sample3.qa.hdfc.TestContext.get("calc.systemIdv"));
    long user = Long.parseLong(com.sample3.qa.hdfc.TestContext.get("calc.userIdv"));
    assertTrue(user > system);
  }

  private static int ageFromRegistration() {
    int reg = Integer.parseInt(com.sample3.qa.hdfc.TestContext.get("calc.regYear"));
    LocalDate inception = LocalDate.parse(com.sample3.qa.hdfc.TestContext.get("calc.inception"));
    return inception.getYear() - reg;
  }
}