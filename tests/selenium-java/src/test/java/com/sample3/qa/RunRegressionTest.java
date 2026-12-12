package com.sample3.qa;

import io.cucumber.testng.AbstractTestNGCucumberTests;
import io.cucumber.testng.CucumberOptions;
import org.testng.annotations.DataProvider;

@CucumberOptions(
    features = "../../features/workspace_auth",
    glue = "com.sample3.qa",
    tags = "@regression and @selenium",
    plugin = {
      "pretty",
      "json:target/cucumber-reports/cucumber.json",
      "junit:target/cucumber-reports/cucumber.junit.xml"
    })
public class RunRegressionTest extends AbstractTestNGCucumberTests {
  @Override
  @DataProvider(parallel = false)
  public Object[][] scenarios() {
    return super.scenarios();
  }
}