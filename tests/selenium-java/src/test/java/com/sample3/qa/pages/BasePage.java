package com.sample3.qa.pages;

import com.sample3.qa.TestContext;
import java.time.Duration;
import org.openqa.selenium.By;
import org.openqa.selenium.WebDriver;
import org.openqa.selenium.WebElement;
import org.openqa.selenium.support.ui.ExpectedConditions;
import org.openqa.selenium.support.ui.WebDriverWait;

public abstract class BasePage {
  protected WebDriver driver() {
    return TestContext.driver;
  }

  protected String url(String path) {
    String base = TestContext.baseUrl.replaceAll("/$", "");
    return base + path;
  }

  protected WebElement waitVisible(By locator, int seconds) {
    return new WebDriverWait(driver(), Duration.ofSeconds(seconds))
        .until(ExpectedConditions.visibilityOfElementLocated(locator));
  }

  protected void clickButton(String name) {
    WebElement btn =
        driver().findElements(By.xpath("//button[normalize-space()='" + name + "']")).stream()
            .filter(WebElement::isDisplayed)
            .findFirst()
            .orElseGet(
                () ->
                    driver()
                        .findElement(
                            By.xpath("//button[contains(normalize-space(),'" + name + "')]")));
    btn.click();
  }

  protected WebElement labeledInput(String labelText) {
    return driver()
        .findElement(By.xpath("//label[contains(.,'" + labelText + "')]/following::input[1]"));
  }
}