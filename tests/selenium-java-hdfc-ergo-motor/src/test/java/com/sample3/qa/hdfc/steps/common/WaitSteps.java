package com.sample3.qa.hdfc.steps.common;

import com.sample3.qa.hdfc.support.HdfcErgoJourney;
import io.cucumber.java.en.Then;
import io.cucumber.java.en.When;

public class WaitSteps {

  @When("I wait up to {int} seconds until the HDFC ERGO loader is not visible")
  public void waitLoaderGone(int seconds) {
    HdfcErgoJourney.page().waitLoaderInvisible(seconds);
  }

  @When("I wait until the HDFC ERGO loader is not visible")
  public void waitLoaderDefault() {
    HdfcErgoJourney.page().waitLoaderInvisible(120);
  }

  @When("I wait up to {int} seconds for HDFC ERGO payment processing to complete")
  public void waitPayment(int seconds) {
    HdfcErgoJourney.page().waitLoaderInvisible(seconds);
  }

  @When("I wait until HDFC ERGO premium is recalculated")
  public void waitPremiumRecalc() {
    long before = com.sample3.qa.hdfc.TestContext.parseStoredAmount("hdfc.premium.before");
    if (before == 0L) {
      before = HdfcErgoJourney.page().readFooterPremiumAmount();
    }
    HdfcErgoJourney.page().waitPremiumChange(before);
  }
}