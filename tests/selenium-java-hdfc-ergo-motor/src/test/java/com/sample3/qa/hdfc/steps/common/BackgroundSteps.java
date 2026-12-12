package com.sample3.qa.hdfc.steps.common;

import com.sample3.qa.hdfc.TestContext;
import com.sample3.qa.hdfc.support.HdfcErgoJourney;
import io.cucumber.java.en.Given;
import java.net.HttpURLConnection;
import java.net.URI;

public class BackgroundSteps {

  @Given("the HDFC ERGO motor portal is available")
  public void portalAvailable() throws Exception {
    URI uri = URI.create(TestContext.motorBaseUrl() + "/");
    HttpURLConnection conn = (HttpURLConnection) uri.toURL().openConnection();
    conn.setRequestMethod("GET");
    conn.setConnectTimeout(15_000);
    conn.setReadTimeout(15_000);
    int code = conn.getResponseCode();
    if (code >= 500) {
      throw new IllegalStateException("HDFC ERGO motor portal returned HTTP " + code);
    }
  }

  @Given("I am on the HDFC ERGO motor home page with no active quote session")
  public void homeNoSession() {
    HdfcErgoJourney.homeNoSession();
  }

  @Given("HDFC ERGO payment gateway is in UAT test mode")
  public void paymentUat() {
    if (!TestContext.hdfcErgoUat()) {
      throw new org.testng.SkipException("hdfcErgo.uat not enabled");
    }
  }
}