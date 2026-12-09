package com.sample3.qa.hooks;

import com.sample3.qa.support.DriverFactory;
import io.cucumber.java.After;
import io.cucumber.java.Before;
import io.cucumber.java.Scenario;
import org.openqa.selenium.OutputType;
import org.openqa.selenium.TakesScreenshot;
import org.openqa.selenium.WebDriver;

public class Hooks {

    @Before(order = 0)
    public void startDriver() {
        DriverFactory.initDriver();
    }

    @After(order = 0)
    public void stopDriver(Scenario scenario) {
        WebDriver driver = DriverFactory.driverOrNull();
        if (driver == null) {
            return;
        }
        if (scenario.isFailed() && driver instanceof TakesScreenshot screenshot) {
            byte[] png = screenshot.getScreenshotAs(OutputType.BYTES);
            scenario.attach(png, "image/png", "failure");
        }
        DriverFactory.quitDriver();
    }
}