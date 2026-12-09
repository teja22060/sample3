package com.sample3.qa;

import io.cucumber.testng.AbstractTestNGCucumberTests;
import io.cucumber.testng.CucumberOptions;
import org.testng.annotations.DataProvider;

@CucumberOptions(
        features = "target/test-features",
        glue = {"com.sample3.qa.steps", "com.sample3.qa.hooks"},
        tags = "@regression and @ui and not @wip",
        plugin = {"pretty", "html:target/cucumber-regression.html"})
public class RunRegressionTest extends AbstractTestNGCucumberTests {

    @Override
    @DataProvider(parallel = false)
    public Object[][] scenarios() {
        return super.scenarios();
    }
}