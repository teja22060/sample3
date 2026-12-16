package com.sample3.qa.razorpay.steps.common;

import com.sample3.qa.razorpay.TestContext;
import com.sample3.qa.razorpay.support.MockDataLoader;
import io.cucumber.java.en.Given;
import java.io.IOException;

public class MockDataSteps {

  @Given("Razorpay onboarding test data is loaded from {string}")
  public void loadMockData(String ignoredPath) throws IOException {
    TestContext.setMockRoot(MockDataLoader.loadRoot());
  }
}