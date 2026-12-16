package com.sample3.qa.razorpay.hooks;

import com.sample3.qa.razorpay.TestContext;
import com.sample3.qa.razorpay.support.WireMockSupport;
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

  private static boolean wiremockStarted;

  @Before(order = 0)
  public void startWireMock() {
    if (!wiremockStarted) {
      WireMockSupport.start();
      wiremockStarted = true;
    }
  }

  @Before(order = 1)
  public void startBrowser(Scenario scenario) {
    if (scenario.getSourceTagNames().contains("@no_browser")) {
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

  @Before(order = 2)
  public void clearState() {
    TestContext.clearScenario();
  }

  @After
  public void after(Scenario scenario) {
    WebDriver driver = TestContext.driver();
    if (driver != null) {
      if (scenario.isFailed()) {
        capture(driver, scenario.getName());
      }
      driver.quit();
      TestContext.removeDriver();
    }
  }

  @After(order = 100)
  public void stopWireMockOnce() {
    // WireMock stays up for the Maven test suite; JVM exit cleans the port.
  }

  private void capture(WebDriver driver, String name) {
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