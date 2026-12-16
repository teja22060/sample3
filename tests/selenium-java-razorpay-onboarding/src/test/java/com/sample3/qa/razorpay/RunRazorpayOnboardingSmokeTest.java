package com.sample3.qa.razorpay;

import io.cucumber.testng.AbstractTestNGCucumberTests;
import io.cucumber.testng.CucumberOptions;
import org.testng.annotations.DataProvider;

@CucumberOptions(
    features = "../../features/razorpay_onboarding/testcases",
    glue = "com.sample3.qa.razorpay",
    tags = "@razorpay and @smoke and @selenium",
    plugin = {
      "pretty",
      "json:target/cucumber-reports/razorpay-smoke.json",
      "junit:target/cucumber-reports/razorpay-smoke.junit.xml"
    })
public class RunRazorpayOnboardingSmokeTest extends AbstractTestNGCucumberTests {
  @Override
  @DataProvider(parallel = false)
  public Object[][] scenarios() {
    return super.scenarios();
  }
}