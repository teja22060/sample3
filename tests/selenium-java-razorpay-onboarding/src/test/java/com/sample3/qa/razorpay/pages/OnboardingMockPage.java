package com.sample3.qa.razorpay.pages;

import com.sample3.qa.razorpay.TestContext;
import java.nio.file.Path;
import java.time.Duration;
import org.openqa.selenium.By;
import org.openqa.selenium.WebDriver;
import org.openqa.selenium.WebElement;
import org.openqa.selenium.support.ui.ExpectedCondition;
import org.openqa.selenium.support.ui.ExpectedConditions;
import org.openqa.selenium.support.ui.WebDriverWait;

public class OnboardingMockPage {
  private final WebDriver driver;

  public OnboardingMockPage(WebDriver driver) {
    this.driver = driver;
  }

  public static OnboardingMockPage get() {
    return new OnboardingMockPage(TestContext.driver());
  }

  public WebDriverWait waitSeconds(int seconds) {
    return new WebDriverWait(driver, Duration.ofSeconds(seconds));
  }

  public void openRoute(String route) {
    driver.get(TestContext.mockBaseUrl() + "/onboarding/index.html#/" + route);
  }

  public void clickContinue() {
    driver.findElement(By.id("btn-continue")).click();
  }

  public void uploadTo(String uploadKey, Path file) {
    By input = By.cssSelector("input[data-upload-input=\"" + uploadKey + "\"]");
    if (driver.findElements(input).isEmpty()) {
      input = By.cssSelector("input[type=file]");
    }
    WebElement el = driver.findElement(input);
    el.sendKeys(file.toAbsolutePath().toString());
  }

  public boolean isVisibleById(String id) {
    return !driver.findElements(By.id(id)).isEmpty()
        && driver.findElement(By.id(id)).isDisplayed();
  }

  public void waitUntilHidden(String elementId, int timeoutSec) {
    waitSeconds(timeoutSec)
        .until(
            ExpectedConditions.invisibilityOfElementLocated(By.id(elementId)));
  }

  public void waitUntilHeadingVisible(String heading, int timeoutSec) {
    waitSeconds(timeoutSec)
        .until(
            (ExpectedCondition<Boolean>)
                d -> d.getPageSource().contains(heading));
  }

  public void waitUntilTextGone(String text, int timeoutSec) {
    waitSeconds(timeoutSec)
        .until((ExpectedCondition<Boolean>) d -> !d.getPageSource().contains(text));
  }

  public boolean pageContains(String text) {
    return driver.getPageSource().contains(text);
  }

  public void enterProfilingPan(String pan) {
    driver.findElement(By.cssSelector("[data-testid=profiling-pan]")).clear();
    driver.findElement(By.cssSelector("[data-testid=profiling-pan]")).sendKeys(pan);
  }

  public void enterOtp(String otp) {
    var boxes = driver.findElements(By.cssSelector(".otp-box"));
    for (int i = 0; i < Math.min(otp.length(), boxes.size()); i++) {
      boxes.get(i).sendKeys(String.valueOf(otp.charAt(i)));
    }
  }
}