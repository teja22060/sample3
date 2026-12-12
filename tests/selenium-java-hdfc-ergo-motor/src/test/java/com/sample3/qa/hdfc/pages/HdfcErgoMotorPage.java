package com.sample3.qa.hdfc.pages;

import com.sample3.qa.hdfc.TestContext;
import java.time.Duration;
import java.util.List;
import org.openqa.selenium.By;
import org.openqa.selenium.JavascriptExecutor;
import org.openqa.selenium.Keys;
import org.openqa.selenium.WebDriver;
import org.openqa.selenium.WebElement;
import org.openqa.selenium.support.ui.ExpectedConditions;
import org.openqa.selenium.support.ui.WebDriverWait;

public class HdfcErgoMotorPage {
  private final WebDriver driver;

  public HdfcErgoMotorPage(WebDriver driver) {
    this.driver = driver;
  }

  public WebDriverWait waitSeconds(long seconds) {
    return new WebDriverWait(driver, Duration.ofSeconds(seconds));
  }

  public void openHome() {
    driver.get(TestContext.motorBaseUrl() + "/");
  }

  public void openPath(String path) {
    String p = path.startsWith("/") ? path : "/" + path;
    driver.get(TestContext.motorBaseUrl() + p);
  }

  public void clearCookies() {
    driver.manage().deleteAllCookies();
  }

  public String currentUrl() {
    return driver.getCurrentUrl();
  }

  public By registrationInput() {
    return By.xpath(
        "//input[contains(@placeholder,'Registration') or contains(@placeholder,'registration')]"
            + " | //input[contains(translate(@aria-label,'REGISTRATION','registration'),'registration')]");
  }

  public By buttonWithText(String text) {
    return By.xpath(
        "//button[contains(normalize-space(),'"
            + text
            + "')]"
            + " | //a[contains(normalize-space(),'"
            + text
            + "')]"
            + " | //*[self::button or self::a][normalize-space()='"
            + text
            + "']");
  }

  public By linkWithText(String text) {
    return By.xpath("//a[contains(normalize-space(),'" + text + "')]");
  }

  public By loaderContaining(String text) {
    return By.xpath("//*[contains(normalize-space(),'" + text + "')]");
  }

  public By headingContaining(String text) {
    return By.xpath(
        "//h1[contains(normalize-space(),'"
            + text
            + "')]"
            + " | //h2[contains(normalize-space(),'"
            + text
            + "')]"
            + " | //*[contains(@class,'heading') and contains(normalize-space(),'"
            + text
            + "')]");
  }

  public void enterRegistration(String reg) {
    WebElement input = waitSeconds(30).until(ExpectedConditions.visibilityOfElementLocated(registrationInput()));
    input.clear();
    input.sendKeys(reg);
  }

  public void clickButton(String text) {
    WebElement btn = waitSeconds(30).until(ExpectedConditions.elementToBeClickable(buttonWithText(text)));
    btn.click();
  }

  public boolean isButtonEnabled(String text) {
    List<WebElement> els = driver.findElements(buttonWithText(text));
    if (els.isEmpty()) {
      return false;
    }
    return els.getFirst().isEnabled();
  }

  public void clickLink(String text) {
    waitSeconds(30).until(ExpectedConditions.elementToBeClickable(linkWithText(text))).click();
  }

  public void waitLoaderInvisible(long timeoutSec) {
    WebDriverWait w = waitSeconds(timeoutSec);
    w.until(
        d -> {
          List<WebElement> fetching =
              d.findElements(By.xpath("//*[contains(text(),'Fetching your vehicle details')]"));
          List<WebElement> validating =
              d.findElements(
                  By.xpath(
                      "//*[contains(text(),'Validating vehicle') or contains(text(),'Validating your vehicle')]"));
          boolean busy =
              fetching.stream().anyMatch(WebElement::isDisplayed)
                  || validating.stream().anyMatch(WebElement::isDisplayed);
          return !busy;
        });
  }

  public boolean isLoaderTextVisible(String text) {
    return driver.findElements(loaderContaining(text)).stream().anyMatch(WebElement::isDisplayed);
  }

  public void openComboByLabel(String label) {
    By field =
        By.xpath(
            "//label[contains(normalize-space(),'"
                + label
                + "')]/following::*[self::input or self::button][1]"
                + " | //*[contains(normalize-space(),'"
                + label
                + "')]/following::button[1]"
                + " | //*[contains(normalize-space(),'"
                + label
                + "')]/ancestor::div[1]//button");
    waitSeconds(20).until(ExpectedConditions.elementToBeClickable(field)).click();
  }

  public void selectDropdownOption(String option) {
    By opt =
        By.xpath(
            "//*[@role='option' or @role='menuitem'][contains(normalize-space(),'"
                + option
                + "')]"
                + " | //li[contains(normalize-space(),'"
                + option
                + "')]"
                + " | //div[contains(@class,'option')][contains(normalize-space(),'"
                + option
                + "')]");
    waitSeconds(20).until(ExpectedConditions.elementToBeClickable(opt)).click();
  }

  public void typeInLabeledField(String label, String value) {
    By input =
        By.xpath(
            "//label[contains(normalize-space(),'"
                + label
                + "')]/following::input[1]"
                + " | //*[contains(normalize-space(),'"
                + label
                + "')]/following::input[1]");
    WebElement el = waitSeconds(20).until(ExpectedConditions.visibilityOfElementLocated(input));
    el.clear();
    el.sendKeys(value);
  }

  public void selectCitySuggestion(String city) {
    By suggestion =
        By.xpath(
            "//*[contains(normalize-space(),'"
                + city
                + "') and (self::li or self::div[@role='option'] or contains(@class,'option'))]");
    waitSeconds(20).until(ExpectedConditions.elementToBeClickable(suggestion)).click();
  }

  public long readFooterPremiumAmount() {
    By footer =
        By.xpath(
            "//*[contains(normalize-space(),'Incl') and contains(normalize-space(),'GST')]/preceding::*[contains(text(),'₹')][1]"
                + " | //footer//*[contains(text(),'₹')]"
                + " | //*[contains(@class,'fixed') or contains(@class,'sticky')]//*[contains(text(),'₹')]");
    String text =
        waitSeconds(30)
            .until(ExpectedConditions.visibilityOfElementLocated(footer))
            .getText()
            .replaceAll("[^0-9]", "");
    return text.isEmpty() ? 0L : Long.parseLong(text);
  }

  public void storeFooterPremium(String key) {
    TestContext.put(key, String.valueOf(readFooterPremiumAmount()));
  }

  public void openPremiumBreakup() {
    clickLink("Premium Breakup");
  }

  public void closePremiumBreakupOkay() {
    clickButton("Okay");
  }

  public String pageSourceContainsRupeeBlock() {
    return driver.getPageSource();
  }

  public void toggleAddon(String name) {
    By row =
        By.xpath(
            "//*[contains(normalize-space(),'"
                + name
                + "')]/ancestor::label | //label[contains(normalize-space(),'"
                + name
                + "')]"
                + " | //*[contains(normalize-space(),'"
                + name
                + "')]/preceding::input[@type='checkbox'][1]");
    List<WebElement> els = driver.findElements(row);
    WebElement target = els.isEmpty() ? null : els.getFirst();
    if (target == null) {
      By check =
          By.xpath("//input[@type='checkbox']/following::*[contains(.,'" + name + "')][1]/preceding::input[1]");
      target = waitSeconds(10).until(ExpectedConditions.elementToBeClickable(check));
    }
    target.click();
  }

  public void waitPremiumChange(long previous) {
    waitSeconds(45)
        .until(
            d -> {
              try {
                return readFooterPremiumAmount() != previous;
              } catch (Exception e) {
                return false;
              }
            });
  }

  public void completeManualVehicle(String make, String model, String year, String city) {
    openComboByLabel("Car Make");
    selectDropdownOption(make);
    openComboByLabel("Car Model");
    selectDropdownOption(model);
    openComboByLabel("Registration Year");
    selectDropdownOption(year);
    typeInLabeledField("Registration City", city.substring(0, Math.min(5, city.length())));
    selectCitySuggestion(city);
    clickButton("Get Quote");
    waitLoaderInvisible(120);
  }

  public void fillAdditionalDetailsDefaults() {
    try {
      typeInLabeledField("Engine No", "23423423");
      typeInLabeledField("Chassis No", "W3T54T64EESGSD");
    } catch (Exception ignored) {
      // fields may pre-fill
    }
    openComboByLabel("Insurer Name");
    selectDropdownOption("ACKO");
    typeInLabeledField("Policy No", "POLTEST123456");
    driver.findElement(By.tagName("body")).sendKeys(Keys.TAB);
  }

  public void clickProceed() {
    clickButton("Proceed");
  }
}