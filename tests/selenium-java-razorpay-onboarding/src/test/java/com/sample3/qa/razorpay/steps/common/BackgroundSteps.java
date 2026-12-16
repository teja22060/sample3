package com.sample3.qa.razorpay.steps.common;

import com.sample3.qa.razorpay.support.RazorpayJourney;
import com.sample3.qa.razorpay.support.WireMockSupport;
import io.cucumber.java.en.Given;
import java.net.HttpURLConnection;
import java.net.URI;

public class BackgroundSteps {

  @Given("Razorpay accounts and easy onboarding hosts are reachable")
  public void hostsReachable() throws Exception {
    assertOk(WireMockSupport.baseUrl() + "/onboarding/index.html");
  }

  @Given("Razorpay easy onboarding is available")
  public void easyOnboarding() throws Exception {
    hostsReachable();
  }

  @Given("Razorpay dashboard is available")
  public void dashboard() throws Exception {
    assertOk(WireMockSupport.baseUrl() + "/onboarding/index.html#/dashboard");
  }

  private void assertOk(String url) throws Exception {
    HttpURLConnection conn = (HttpURLConnection) URI.create(url).toURL().openConnection();
    conn.setConnectTimeout(10_000);
    conn.setReadTimeout(10_000);
    int code = conn.getResponseCode();
    if (code >= 500) {
      throw new IllegalStateException("Mock host returned HTTP " + code + " for " + url);
    }
  }

  @Given("mock entity {string} is selected for profiling")
  public void selectEntity(String entityKey) {
    com.sample3.qa.razorpay.TestContext.setEntityKey(entityKey);
  }
}