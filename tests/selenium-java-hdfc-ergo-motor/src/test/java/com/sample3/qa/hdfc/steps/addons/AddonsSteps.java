package com.sample3.qa.hdfc.steps.addons;

import com.sample3.qa.hdfc.support.HdfcErgoJourney;
import io.cucumber.java.en.When;

public class AddonsSteps {

  @When("I select HDFC ERGO add-on {string}")
  public void select(String name) {
    HdfcErgoJourney.page().toggleAddon(name);
  }

  @When("I deselect HDFC ERGO add-on {string}")
  public void deselect(String name) {
    HdfcErgoJourney.page().toggleAddon(name);
  }
}