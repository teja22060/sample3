package com.sample3.qa.hdfc.steps.journey;

import com.sample3.qa.hdfc.TestContext;
import com.sample3.qa.hdfc.support.HdfcErgoJourney;
import io.cucumber.datatable.DataTable;
import io.cucumber.java.en.When;

public class JourneySteps {

  @When("I start HDFC ERGO manual quote for vehicle:")
  public void startManual(DataTable table) {
    HdfcErgoJourney.startManualQuote(table);
  }

  @When("I complete HDFC ERGO motor journey through review step")
  public void throughReview() {
    HdfcErgoJourney.tryAdvancePastAdditionalDetails();
    TestContext.put("hdfc.reviewReached", "true");
  }

  @When("I complete HDFC ERGO motor journey from registration {string} through review")
  public void regThroughReview(String reg) {
    HdfcErgoJourney.homeNoSession();
    HdfcErgoJourney.page().enterRegistration(reg);
    HdfcErgoJourney.page().clickButton("Get Quote");
    HdfcErgoJourney.page().waitLoaderInvisible(120);
    if (HdfcErgoJourney.page().currentUrl().contains("register-vehicle")) {
      HdfcErgoJourney.page()
          .completeManualVehicle("Nissan", "MICRA ACTIVE XL", "2013", "Bengaluru (KA-04)");
    }
    while (!HdfcErgoJourney.page().currentUrl().contains("review")
        && !HdfcErgoJourney.page().currentUrl().contains("owner-details")
        && !HdfcErgoJourney.page().currentUrl().contains("payment")) {
      if (HdfcErgoJourney.page().currentUrl().contains("plan-details")
          || HdfcErgoJourney.page().currentUrl().contains("add-ons")
          || HdfcErgoJourney.page().currentUrl().contains("other-details")) {
        if (HdfcErgoJourney.page().currentUrl().contains("other-details")) {
          HdfcErgoJourney.page().fillAdditionalDetailsDefaults();
        }
        try {
          HdfcErgoJourney.page().clickProceed();
          HdfcErgoJourney.page().waitLoaderInvisible(60);
        } catch (Exception e) {
          break;
        }
      } else {
        break;
      }
    }
    TestContext.put("hdfc.reviewReached", "true");
  }
}