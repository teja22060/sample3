package com.sample3.qa.hdfc;

import io.cucumber.testng.AbstractTestNGCucumberTests;
import io.cucumber.testng.CucumberOptions;
import org.testng.annotations.DataProvider;

@CucumberOptions(
    features = "../../features/hdfc_ergo_motor",
    glue = "com.sample3.qa.hdfc",
    tags = "@hdfc_ergo and (@selenium or @calc)",
    plugin = {
      "pretty",
      "json:target/cucumber-reports/hdfc-ergo.json",
      "junit:target/cucumber-reports/hdfc-ergo.junit.xml"
    })
public class RunHdfcErgoMotorTest extends AbstractTestNGCucumberTests {
  @Override
  @DataProvider(parallel = false)
  public Object[][] scenarios() {
    return super.scenarios();
  }
}