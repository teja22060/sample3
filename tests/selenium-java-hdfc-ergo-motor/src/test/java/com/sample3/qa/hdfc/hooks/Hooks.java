package com.sample3.qa.hdfc.hooks;

import com.sample3.qa.hdfc.TestContext;
import io.cucumber.java.After;
import io.cucumber.java.Before;
import io.cucumber.java.Scenario;
import io.github.bonigarcia.wdm.WebDriverManager;
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.time.Duration;
import java.util.HashMap;
import org.openqa.selenium.OutputType;
import org.openqa.selenium.TakesScreenshot;
import org.openqa.selenium.WebDriver;
import org.openqa.selenium.chrome.ChromeDriver;
import org.openqa.selenium.chrome.ChromeOptions;

public class Hooks {

  @Before(order = 0)
  public void startBrowser(Scenario scenario) {
    boolean calcOnly =
        scenario.getSourceTagNames().contains("@calc")
            && !scenario.getSourceTagNames().contains("@selenium");
    if (calcOnly) {
      return;
    }
    if (TestContext.driver() != null) {
      return;
    }
    WebDriverManager.chromedriver().setup();
    ChromeOptions options = new ChromeOptions();
    if (TestContext.headless()) {
      options.addArguments("--headless=new", "--window-size=1400,900");
    }
    options.addArguments("--no-sandbox", "--disable-dev-shm-usage");
    options.setExperimentalOption("prefs", new HashMap<>());
    WebDriver driver = new ChromeDriver(options);
    driver.manage().timeouts().implicitlyWait(Duration.ofSeconds(0));
    driver.manage().timeouts().pageLoadTimeout(Duration.ofSeconds(60));
    driver.manage().window().maximize();
    TestContext.setDriver(driver);
  }

  @Before("@payment_test_mode")
  public void requireHdfcUatForPayment() {
    if (!TestContext.hdfcErgoUat()) {
      throw new org.testng.SkipException(
          "Set -DhdfcErgo.uat=true to run @payment_test_mode HDFC ERGO payment scenarios");
    }
  }

  @Before(order = 1)
  public void clearScenarioState() {
    TestContext.clearScenario();
  }

  @After
  public void afterScenario(Scenario scenario) {
    WebDriver driver = TestContext.driver();
    if (driver == null) {
      return;
    }
    if (scenario.isFailed()) {
      captureScreenshot(driver, scenario.getName());
    }
    driver.quit();
    TestContext.removeDriver();
  }

  private void captureScreenshot(WebDriver driver, String name) {
    if (!(driver instanceof TakesScreenshot shot)) {
      return;
    }
    byte[] png = shot.getScreenshotAs(OutputType.BYTES);
    Path dir = Path.of("target", "screenshots");
    try {
      Files.createDirectories(dir);
      String safe = name.replaceAll("[^a-zA-Z0-9_-]+", "_");
      Files.write(dir.resolve(safe + ".png"), png);
    } catch (IOException ignored) {
      // best-effort
    }
  }
}