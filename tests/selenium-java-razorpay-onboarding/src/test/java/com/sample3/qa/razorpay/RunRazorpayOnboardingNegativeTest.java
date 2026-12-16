package com.sample3.qa.razorpay;

import io.cucumber.testng.AbstractTestNGCucumberTests;
import io.cucumber.testng.CucumberOptions;
import org.testng.annotations.DataProvider;

@CucumberOptions(
    features = "../../features/razorpay_onboarding/testcases/negative_validation",
    glue = "com.sample3.qa.razorpay",
    tags = "@razorpay and @negative and @selenium",
    plugin = {
      "pretty",
      "json:target/cucumber-reports/razorpay-negative.json",
      "junit:target/cucumber-reports/razorpay-negative.junit.xml"
    })
public class RunRazorpayOnboardingNegativeTest extends AbstractTestNGCucumberTests {
  @Override
  @DataProvider(parallel = false)
  public Object[][] scenarios() {
    return super.scenarios();
  }
}