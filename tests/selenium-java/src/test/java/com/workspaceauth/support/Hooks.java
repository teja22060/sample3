package com.workspaceauth.support;

import io.cucumber.java.After;
import io.cucumber.java.Before;
import io.cucumber.java.Scenario;
import io.github.bonigarcia.wdm.WebDriverManager;
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.time.Duration;
import java.time.Instant;
import org.openqa.selenium.OutputType;
import org.openqa.selenium.TakesScreenshot;
import org.openqa.selenium.WebDriver;
import org.openqa.selenium.chrome.ChromeDriver;
import org.openqa.selenium.chrome.ChromeOptions;

public class Hooks {

    private static final Path SCREENSHOT_DIR =
            Paths.get("..", "reports", "raw", "selenium", "screenshots").normalize();

    @Before
    public void startBrowser() {
        WebDriverManager.chromedriver().setup();
        ChromeOptions options = new ChromeOptions();
        if (!"1".equals(System.getenv("HEADED"))) {
            options.addArguments("--headless=new");
        }
        options.addArguments("--window-size=1400,900", "--remote-allow-origins=*");
        ChromeDriver driver = new ChromeDriver(options);
        driver.manage().timeouts().pageLoadTimeout(Duration.ofSeconds(45));
        driver.manage().timeouts().scriptTimeout(Duration.ofSeconds(30));
        TestContext.setDriver(driver);
    }

    @After
    public void stopBrowser(Scenario scenario) {
        WebDriver driver = TestContext.driver();
        boolean capture =
                scenario.isFailed() || "1".equals(System.getenv("SCREENSHOT_ALWAYS"));
        if (capture && driver instanceof TakesScreenshot) {
            TakesScreenshot shooter = (TakesScreenshot) driver;
            try {
                Files.createDirectories(SCREENSHOT_DIR);
                String safeName = scenario.getName().replaceAll("[^\\w.-]+", "_");
                if (safeName.length() > 120) {
                    safeName = safeName.substring(0, 120);
                }
                String suffix = scenario.isFailed() ? "failure" : "step";
                String stamp = Instant.now().toString().replace(":", "-").replace(".", "-");
                Path file = SCREENSHOT_DIR.resolve(safeName + "-" + stamp + "-" + suffix + ".png");
                Files.write(file, shooter.getScreenshotAs(OutputType.BYTES));
                scenario.attach(file.toUri().toString(), "text/uri-list", "screenshot");
                System.out.println("Screenshot: " + file.toAbsolutePath());
            } catch (IOException e) {
                System.err.println("Could not save screenshot: " + e.getMessage());
            }
        }
        TestContext.clear();
    }
}