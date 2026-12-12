package com.sample3.qa.hdfc;

import io.cucumber.testng.AbstractTestNGCucumberTests;
import io.cucumber.testng.CucumberOptions;
import org.testng.annotations.DataProvider;

@CucumberOptions(
    features = "../../features/hdfc_ergo_motor",
    glue = "com.sample3.qa.hdfc",
    tags = "@hdfc_ergo and @smoke and @selenium",
    plugin = {"pretty"})
public class RunHdfcErgoMotorSmokeTest extends AbstractTestNGCucumberTests {
  @Override
  @DataProvider(parallel = false)
  public Object[][] scenarios() {
    return super.scenarios();
  }
}