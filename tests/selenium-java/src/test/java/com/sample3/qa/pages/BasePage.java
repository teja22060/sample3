package com.sample3.qa.pages;

import com.sample3.qa.TestContext;
import java.time.Duration;
import org.openqa.selenium.By;
import org.openqa.selenium.JavascriptExecutor;
import org.openqa.selenium.WebDriver;
import org.openqa.selenium.WebElement;
import org.openqa.selenium.support.ui.ExpectedConditions;
import org.openqa.selenium.support.ui.WebDriverWait;

public abstract class BasePage {
  protected final WebDriver driver;
  protected final WebDriverWait wait;

  protected BasePage(WebDriver driver) {
    this.driver = driver;
    this.wait = new WebDriverWait(driver, Duration.ofSeconds(20));
  }

  protected static WebDriver driver() {
    return TestContext.driver();
  }

  public void clearSession() {
  ((JavascriptExecutor) driver).executeScript("localStorage.clear(); sessionStorage.clear();");
    driver.manage().deleteAllCookies();
  }

  public void openPath(String path) {
    String p = path.startsWith("/") ? path : "/" + path;
    driver.get(TestContext.baseUrl() + p);
  }

  protected By fieldByLabel(String label) {
    return By.xpath(
        "//label[normalize-space()='"
            + label
            + "']/following::input[1]"
            + " | //label[contains(normalize-space(),'"
            + label
            + "')]/following::input[1]");
  }

  public void setField(String label, String value) {
    WebElement input = wait.until(ExpectedConditions.visibilityOfElementLocated(fieldByLabel(label)));
    input.clear();
    input.sendKeys(value);
  }

  public void clickButtonWithText(String text) {
    By loc =
        By.xpath(
            "//button[normalize-space()='"
                + text
                + "']"
                + " | //input[@type='submit' and normalize-space(@value)='"
                + text
                + "']");
    wait.until(ExpectedConditions.elementToBeClickable(loc)).click();
  }

  public String localStorage(String key) {
    Object v =
        ((JavascriptExecutor) driver)
            .executeScript("return window.localStorage.getItem(arguments[0]);", key);
    return v == null ? null : String.valueOf(v);
  }

  public String pathOnly() {
    String url = driver.getCurrentUrl();
    int idx = url.indexOf("/", url.indexOf("//") + 2);
    return idx < 0 ? "/" : url.substring(idx);
  }
}