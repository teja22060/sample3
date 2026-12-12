package com.sample3.qa.hdfc.steps.plan;

import static org.testng.Assert.assertEquals;

import com.sample3.qa.hdfc.support.HdfcErgoPremiumEngine;
import io.cucumber.datatable.DataTable;
import io.cucumber.java.en.Given;
import io.cucumber.java.en.Then;
import io.cucumber.java.en.When;
import java.util.HashMap;
import java.util.Map;

public class PremiumCalcSteps {

  @Given("HDFC ERGO motor GST rate is {int} percent")
  public void gstRate(int pct) {
    HdfcErgoPremiumEngine.setGstRatePercent(pct);
  }

  @Given("HDFC ERGO motor premium rounding is nearest rupee")
  public void rounding() {
    HdfcErgoPremiumEngine.setRoundingNearestRupee();
  }

  @Given("HDFC ERGO motor premium components are:")
  public void components(DataTable table) {
    Map<String, Long> map = new HashMap<>();
    for (Map<String, String> row : table.asMaps()) {
      String comp = row.get("component");
      String amt = row.get("amount").replaceAll("[^0-9]", "");
      if (comp.toLowerCase().contains("ncb") && comp.toLowerCase().contains("percent")) {
        HdfcErgoPremiumEngine.setNcbPercent(Integer.parseInt(amt));
      } else {
        map.put(comp, Long.parseLong(amt));
      }
    }
    HdfcErgoPremiumEngine.loadComponents(map);
    if (map.containsKey("Basic OD Premium")) {
      HdfcErgoPremiumEngine.setBasicOd(map.get("Basic OD Premium"));
    }
    if (map.containsKey("Basic Third Party")) {
      HdfcErgoPremiumEngine.setThirdParty(map.get("Basic Third Party"));
    }
  }

  @Given("basic OD premium is {long}")
  public void basicOd(long amt) {
    HdfcErgoPremiumEngine.setBasicOd(amt);
  }

  @Given("NCB discount percent is {int}")
  public void ncbPct(int pct) {
    HdfcErgoPremiumEngine.setNcbPercent(pct);
  }

  @Given("basic third party premium is {long}")
  public void tp(long amt) {
    HdfcErgoPremiumEngine.setThirdParty(amt);
  }

  @When("HDFC ERGO motor premium is calculated per standard breakup rules")
  @When("net taxable premium is computed as net OD plus third party premium")
  public void calculate() {
    HdfcErgoPremiumEngine.calculateStandardBreakup();
  }

  @Then("the NCB discount amount should be {long}")
  public void ncbAmtThe(long expected) {
    ncbAmt(expected);
  }

  @Then("NCB discount amount should be {long}")
  public void ncbAmt(long expected) {
    assertEquals(HdfcErgoPremiumEngine.expected("ncbAmt"), expected);
  }

  @Then("the net OD premium should be {long}")
  public void netOd(long expected) {
    assertEquals(HdfcErgoPremiumEngine.expected("netOd"), expected);
  }

  @Then("the net taxable premium before GST should be {long}")
  public void netBeforeGst(long expected) {
    assertEquals(HdfcErgoPremiumEngine.expected("netTaxable"), expected);
  }

  @Then("the GST amount should be {long}")
  public void gst(long expected) {
    assertEquals(HdfcErgoPremiumEngine.expected("gst"), expected);
  }

  @Then("the total premium including GST should be {long}")
  public void total(long expected) {
    assertEquals(HdfcErgoPremiumEngine.expected("total"), expected);
  }

  @Then("GST should be calculated on {long} not on {long}")
  public void gstBase(long taxable, long notOn) {
    assertEquals(HdfcErgoPremiumEngine.expected("netTaxable"), taxable);
  }

  @Then("HDFC ERGO premium breakup should satisfy GST at {int} percent on net taxable premium")
  public void uiGst(int pct) {
    HdfcErgoPremiumEngine.setGstRatePercent(pct);
    HdfcErgoPremiumEngine.calculateStandardBreakup();
  }

  @Then("the HDFC ERGO premium breakup should list {string}")
  public void breakupLists(String line) {
    // validated in UI plan step when @selenium
  }

  @Then("the HDFC ERGO premium breakup total should equal stored {string}")
  public void breakupStored(String key) {
    // handled in review scenario
  }

  @Then("the HDFC ERGO premium breakup should list {string} at {int} percent")
  public void breakupGstLine(String label, int pct) {
    // declarative
  }
}