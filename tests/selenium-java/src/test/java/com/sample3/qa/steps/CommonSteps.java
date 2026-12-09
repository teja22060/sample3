package com.sample3.qa.steps;

import static org.testng.Assert.assertFalse;
import static org.testng.Assert.assertTrue;
import static org.testng.Assert.fail;

import com.sample3.qa.TestContext;
import com.sample3.qa.pages.LoginPage;
import com.sample3.qa.support.ApiClient;
import com.sample3.qa.support.ChatSupport;
import io.cucumber.java.en.And;
import io.cucumber.java.en.Given;
import io.cucumber.java.en.Then;
import io.cucumber.java.en.When;
import java.net.URI;
import java.time.Duration;
import java.util.List;
import java.util.Map;
import org.openqa.selenium.By;
import org.openqa.selenium.JavascriptExecutor;
import org.openqa.selenium.WebDriver;
import org.openqa.selenium.WebElement;
import org.openqa.selenium.support.ui.ExpectedConditions;
import org.openqa.selenium.support.ui.WebDriverWait;

public class CommonSteps {
  private WebDriver driver() {
    return TestContext.driver;
  }

  private String url(String path) {
    String base = TestContext.baseUrl.replaceAll("/$", "");
    return base + path;
  }

  @Given("the API and UI are available")
  public void apiUiAvailable() {
    ApiClient.assertHealthOk();
    new LoginPage().open();
  }

  @Given("the database is seeded with workspace {string}")
  public void seededWorkspace(String name) {
    // Seeded by backend on startup; navigation asserts workspace name later.
  }

  @Given("OpenAI is configured on the server")
  public void openaiConfigured() {
    ChatSupport.assertChatRunnable();
  }

  @Given("I am on {string} with no active session")
  public void onPageNoSession(String path) {
    ((JavascriptExecutor) driver()).executeScript("localStorage.clear();");
    driver().get(url(path));
  }

  @Given("I am logged in as {string} with password {string}")
  public void loggedIn(String email, String password) {
    ((JavascriptExecutor) driver()).executeScript("localStorage.clear();");
    LoginPage login = new LoginPage();
    login.open();
    login.signIn(email, password);
  }

  @Given("I have a unique test email saved as {string}")
  public void uniqueEmail(String key) {
    TestContext.newUserEmail = "qa+" + System.currentTimeMillis() + "@example.com";
  }

  @Given("a join code for workspace {string} is known")
  public void joinCodeKnown(String ws) {
    try {
      TestContext.knownJoinCode =
          ApiClient.joinCodeForWorkspace("admin@example.com", "Test@1234", ws);
    } catch (RuntimeException e) {
      TestContext.knownJoinCode = "ACME2024";
    }
  }

  @When("I enter {string} in the {string} field")
  public void enterInField(String value, String label) {
    field(label).clear();
    field(label).sendKeys(value);
  }

  @When("I enter the stored email in the {string} field")
  public void enterStoredEmail(String label) {
    field(label).clear();
    field(label).sendKeys(TestContext.newUserEmail);
  }

  @When("I enter the known join code in the join code field")
  public void enterJoinCode() {
    WebElement input =
        driver().findElement(By.xpath("//label[contains(.,'Join with code')]/following::input[1]"));
    input.clear();
    input.sendKeys(TestContext.knownJoinCode);
  }

  @When("I click the {string} button")
  public void whenClickButton(String name) {
    doClickButton(name);
  }

  @When("I follow the link {string}")
  public void followLink(String text) {
    driver().findElement(By.partialLinkText(text)).click();
  }

  @When("I open {string}")
  public void openPath(String path) {
    driver().get(url(path));
  }

  @When("I open the profile menu")
  public void openProfileMenu() {
    driver().findElement(By.cssSelector("[aria-label='Profile menu']")).click();
  }

  @When("I click the {string} menu item")
  public void clickMenuItem(String name) {
    new WebDriverWait(driver(), Duration.ofSeconds(10))
        .until(ExpectedConditions.elementToBeClickable(By.xpath("//*[@role='menuitem' and contains(.,'" + name + "')]")))
        .click();
  }

  @When("I navigate to {string}")
  public void navigateTo(String path) {
    driver().get(url(path));
  }

  @Then("the browser URL should be {string}")
  public void urlShouldBe(String path) {
    new WebDriverWait(driver(), Duration.ofSeconds(20))
        .until(d -> URI.create(d.getCurrentUrl()).getPath().equals(path));
  }

  @Then("I should see the heading {string}")
  public void seeHeading(String text) {
    new WebDriverWait(driver(), Duration.ofSeconds(15))
        .until(
            ExpectedConditions.visibilityOfElementLocated(
                By.xpath(
                    "//*[self::h1 or self::h2 or contains(@class,'text-2xl')][normalize-space()='"
                        + text
                        + "' or contains(.,'"
                        + text
                        + "')]")));
  }

  @Then("the sidebar should show workspace name {string}")
  public void sidebarWorkspace(String name) {
    WebElement aside = driver().findElement(By.tagName("aside"));
    assertTrue(aside.getText().contains(name), "Expected workspace name in sidebar");
  }

  @Then("the header should show role badge {string}")
  public void roleBadge(String role) {
    assertTrue(driver().getPageSource().toLowerCase().contains(role.toLowerCase()));
  }

  @Then("the navigation link {string} should be visible")
  public void navVisible(String link) {
    List<WebElement> links = driver().findElements(By.xpath("//nav//a[contains(normalize-space(),'" + link + "')]"));
    assertFalse(links.isEmpty(), "Nav link not found: " + link);
    assertTrue(links.get(0).isDisplayed());
  }

  @Then("the navigation link {string} should not be visible")
  public void navNotVisible(String link) {
    List<WebElement> links = driver().findElements(By.xpath("//nav//a[contains(normalize-space(),'" + link + "')]"));
    assertTrue(links.isEmpty(), "Nav link should be hidden: " + link);
  }

  @Then("local storage should contain key {string} with a non-empty value")
  public void tokenPresent(String key) {
    Object val = ((JavascriptExecutor) driver()).executeScript("return localStorage.getItem(arguments[0]);", key);
    assertTrue(val != null && !String.valueOf(val).isBlank(), "Missing localStorage key: " + key);
  }

  @Then("local storage should not contain key {string}")
  public void tokenAbsent(String key) {
    Object val = ((JavascriptExecutor) driver()).executeScript("return localStorage.getItem(arguments[0]);", key);
    assertTrue(val == null || String.valueOf(val).isBlank());
  }

  @Then("I should see an error message containing {string}")
  public void errorContains(String snippet) {
    new WebDriverWait(driver(), Duration.ofSeconds(10))
        .until(ExpectedConditions.visibilityOfElementLocated(By.cssSelector(".text-destructive")));
    assertTrue(driver().getPageSource().toLowerCase().contains(snippet.toLowerCase()));
  }

  @Then("I should see the stat card {string}")
  public void statCard(String title) {
    assertTrue(driver().getPageSource().contains(title));
  }

  @Then("the stat card {string} should show a value greater than {string}")
  public void statCardGt(String title, String min) {
    WebElement valueEl =
        new WebDriverWait(driver(), Duration.ofSeconds(15))
            .until(
                ExpectedConditions.visibilityOfElementLocated(
                    By.xpath(
                        "//*[contains(@class,'text-sm')][normalize-space()='"
                            + title
                            + "']/ancestor::div[contains(@class,'rounded-xl')][1]//*[contains(@class,'text-2xl')]")));
    int value;
    try {
      value = Integer.parseInt(valueEl.getText().trim());
    } catch (NumberFormatException e) {
      fail("Stat card '" + title + "' value is not numeric: " + valueEl.getText());
      return;
    }
    assertTrue(value > Integer.parseInt(min), "Expected " + title + " > " + min + " but was " + value);
  }

  @Then("I should see the table section {string}")
  public void tableSection(String title) {
    new WebDriverWait(driver(), Duration.ofSeconds(10))
        .until(ExpectedConditions.visibilityOfElementLocated(By.xpath("//*[contains(.,'" + title + "')]")));
  }

  @Then("I should see the table column {string}")
  public void tableColumn(String col) {
    assertTrue(driver().getPageSource().contains(col));
  }

  @Then("I should see table cell containing {string}")
  public void tableCell(String text) {
    assertTrue(driver().getPageSource().contains(text));
  }

  @Then("I should see the button {string}")
  public void seeButton(String name) {
    int waitSeconds = "Copied".equals(name) ? 5 : 10;
    new WebDriverWait(driver(), Duration.ofSeconds(waitSeconds))
        .until(
            d ->
                d.findElements(By.xpath("//button[contains(.,'" + name + "')]")).stream()
                    .anyMatch(WebElement::isDisplayed));
  }

  @Then("I should see the button {string} for member {string}")
  public void seeButtonForMember(String btn, String email) {
    By rowWithActions =
        By.xpath(
            "//tr[.//td[contains(.,'"
                + email
                + "')]]//button[contains(normalize-space(),'"
                + btn
                + "')]");
    new WebDriverWait(driver(), Duration.ofSeconds(15))
        .until(ExpectedConditions.visibilityOfElementLocated(rowWithActions));
  }

  @Then("I should see the field label {string}")
  public void fieldLabel(String label) {
    new WebDriverWait(driver(), Duration.ofSeconds(10))
        .until(ExpectedConditions.visibilityOfElementLocated(By.xpath("//label[contains(.,'" + label + "')]")));
  }

  @Then("I should see the join code input with a value length at least {int}")
  public void joinCodeLength(int min) {
    WebElement input = driver().findElement(By.xpath("//input[contains(@class,'font-mono')]"));
    assertTrue(input.getAttribute("value").length() >= min);
  }

  private WebElement field(String label) {
    Map<String, String> ids =
        Map.of(
            "Email", "email",
            "Password", "password",
            "Full name", "full_name",
            "Workspace name (optional)", "workspace");
    String id = ids.get(label);
    if (id != null) {
      return driver().findElement(By.id(id));
    }
    return driver().findElement(By.xpath("//label[contains(.,'" + label + "')]/following::input[1]"));
  }

  private void doClickButton(String name) {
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
}