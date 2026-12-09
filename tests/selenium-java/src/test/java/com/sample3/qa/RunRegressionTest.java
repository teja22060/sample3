package com.sample3.qa;

import io.cucumber.testng.AbstractTestNGCucumberTests;
import io.cucumber.testng.CucumberOptions;
import org.testng.annotations.DataProvider;

@CucumberOptions(
    features = "../../features",
    glue = "com.sample3.qa",
    plugin = {
      "pretty",
      "html:target/cucumber-reports/cucumber-regression.html",
      "json:target/cucumber-reports/cucumber-regression.json",
      "junit:target/cucumber-reports/cucumber-regression.junit.xml"
    },
    tags = "@selenium and (@regression or @chat) and not @manual-only"
)
public class RunRegressionTest extends AbstractTestNGCucumberTests {
  @Override
  @DataProvider(parallel = false)
  public Object[][] scenarios() {
    return super.scenarios();
  }
}