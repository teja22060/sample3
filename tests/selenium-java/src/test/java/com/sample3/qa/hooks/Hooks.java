package com.sample3.qa.hooks;

import com.sample3.qa.TestContext;
import io.cucumber.java.After;
import io.cucumber.java.Before;
import io.cucumber.java.Scenario;
import io.github.bonigarcia.wdm.WebDriverManager;
import java.time.Duration;
import java.nio.file.Files;
import java.nio.file.Path;
import org.openqa.selenium.OutputType;
import org.openqa.selenium.TakesScreenshot;
import org.openqa.selenium.chrome.ChromeDriver;
import org.openqa.selenium.chrome.ChromeOptions;

public class Hooks {
  @Before
  public void startBrowser() {
    if (TestContext.driver != null) {
      return;
    }
    WebDriverManager.chromedriver().setup();
    ChromeOptions options = new ChromeOptions();
    // Headed on local dev; headless in CI unless -Dheadless=false|true overrides.
    String headlessDefault = System.getenv("CI") != null ? "true" : "false";
    boolean headless = !"false".equalsIgnoreCase(System.getProperty("headless", headlessDefault));
    if (headless) {
      options.addArguments("--headless=new", "--window-size=1280,900");
    } else {
      options.addArguments("--window-size=1280,900", "--start-maximized");
    }
    options.addArguments("--no-sandbox", "--disable-dev-shm-usage");
    TestContext.driver = new ChromeDriver(options);
    TestContext.driver.manage().timeouts().implicitlyWait(Duration.ofSeconds(2));
    TestContext.driver.manage().timeouts().pageLoadTimeout(Duration.ofSeconds(60));
  }

  @After
  public void stopBrowser(Scenario scenario) {
    if (TestContext.driver != null && scenario.isFailed()) {
      try {
        if (TestContext.driver instanceof TakesScreenshot screenshot) {
          byte[] png = screenshot.getScreenshotAs(OutputType.BYTES);
          Path dir = Path.of("target", "screenshots");
          Files.createDirectories(dir);
          String safe =
              scenario.getName().replaceAll("[^a-zA-Z0-9._-]+", "_").replaceAll("^_+|_+$", "");
          Files.write(dir.resolve(safe + ".png"), png);
        }
      } catch (Exception ignored) {
        // Best-effort capture for local debugging
      }
    }
    if (TestContext.driver != null) {
      TestContext.driver.quit();
      TestContext.driver = null;
    }
  }
}