package com.sample3.qa.steps.support;

import com.sample3.qa.TestContext;
import com.sample3.qa.pages.BasePage;
import java.time.Duration;
import org.openqa.selenium.By;
import org.openqa.selenium.WebDriver;
import org.openqa.selenium.support.ui.WebDriverWait;

/** Shared helpers for Cucumber step definition classes. */
public final class StepSupport {
  private StepSupport() {}

  public static WebDriver driver() {
    return TestContext.driver();
  }

  public static WebDriverWait webWait() {
    return new WebDriverWait(driver(), Duration.ofSeconds(20));
  }

  public static BasePage base() {
    return new BasePage(driver()) {};
  }

  public static By heading(String text) {
    return By.xpath(
        "//h1[normalize-space()='"
            + text
            + "'] | //*[@data-slot='card-title' and normalize-space()='"
            + text
            + "']");
  }

  public static By navLink(String link) {
    return By.xpath("//nav//a[contains(normalize-space(),\"" + link + "\")]");
  }

  public static By joinCodeSidebarInput() {
    return By.xpath("//aside//input[@placeholder='ABCDEF12']");
  }

  public static By joinCodeMainInput() {
    return By.xpath("//main//input[contains(@class,'font-mono')]");
  }
}