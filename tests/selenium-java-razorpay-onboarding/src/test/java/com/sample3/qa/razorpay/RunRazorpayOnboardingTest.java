package com.sample3.qa.razorpay;

import io.cucumber.testng.AbstractTestNGCucumberTests;
import io.cucumber.testng.CucumberOptions;
import org.testng.annotations.DataProvider;

@CucumberOptions(
    features = "../../features/razorpay_onboarding/testcases",
    glue = "com.sample3.qa.razorpay",
    tags = "@razorpay and @selenium and not @slow",
    plugin = {
      "pretty",
      "json:target/cucumber-reports/razorpay.json",
      "junit:target/cucumber-reports/razorpay.junit.xml"
    })
public class RunRazorpayOnboardingTest extends AbstractTestNGCucumberTests {
  @Override
  @DataProvider(parallel = false)
  public Object[][] scenarios() {
    return super.scenarios();
  }
}