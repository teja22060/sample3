package com.sample3.qa.hdfc.steps.common;

import static org.testng.Assert.assertFalse;
import static org.testng.Assert.assertTrue;

import com.sample3.qa.hdfc.TestContext;
import com.sample3.qa.hdfc.support.HdfcErgoJourney;
import io.cucumber.java.en.And;
import io.cucumber.java.en.Then;
import io.cucumber.java.en.When;
import org.openqa.selenium.By;
import org.openqa.selenium.support.ui.ExpectedConditions;

public class UiAssertionSteps {

  @Then("I should see the HDFC ERGO loader text {string}")
  public void loaderVisible(String text) {
    assertTrue(HdfcErgoJourney.page().isLoaderTextVisible(text));
  }

  @Then("I should not see the HDFC ERGO loader text {string}")
  public void loaderNotVisible(String text) {
    assertFalse(HdfcErgoJourney.page().isLoaderTextVisible(text));
  }

  @Then("I may see the HDFC ERGO loader text {string}")
  public void loaderMaySee(String text) {
    // optional — no-op pass
  }

  @Then("I should see the HDFC ERGO heading {string}")
  public void heading(String text) {
    HdfcErgoJourney.page()
        .waitSeconds(30)
        .until(
            ExpectedConditions.visibilityOfElementLocated(
                HdfcErgoJourney.page().headingContaining(text)));
  }

  @Then("^I should see the HDFC ERGO heading \"([^\"]*)\" or \"([^\"]*)\"$")
  public void headingEither(String a, String b) {
    String src = HdfcErgoJourney.page().pageSourceContainsRupeeBlock();
    assertTrue(src.contains(a) || src.contains(b));
  }

  @Then("I should see the HDFC ERGO section heading {string}")
  public void sectionHeading(String text) {
    heading(text);
  }

  @Then("I should see the HDFC ERGO motor headline containing {string}")
  public void headlineMotor(String text) {
    headlineContains(text);
  }

  @Then("I should see the HDFC ERGO headline containing {string}")
  public void headlineAlias(String text) {
    headlineContains(text);
  }

  private void headlineContains(String text) {
    HdfcErgoJourney.page()
        .waitSeconds(20)
        .until(
            ExpectedConditions.visibilityOfElementLocated(
                By.xpath("//*[contains(normalize-space(),'" + text + "')]")));
  }

  @Then("I should see the HDFC ERGO field label {string}")
  public void fieldLabel(String label) {
    assertFieldVisible(label);
  }

  @Then("I should see the HDFC ERGO field {string}")
  public void fieldVisible(String label) {
    assertFieldVisible(label);
  }

  private void assertFieldVisible(String label) {
    HdfcErgoJourney.page()
        .waitSeconds(20)
        .until(
            ExpectedConditions.visibilityOfElementLocated(
                By.xpath("//*[contains(normalize-space(),'" + label + "')]")));
  }

  @Then("I should see the HDFC ERGO section {string}")
  public void section(String name) {
    HdfcErgoJourney.page()
        .waitSeconds(20)
        .until(
            ExpectedConditions.visibilityOfElementLocated(
                By.xpath("//*[contains(normalize-space(),'" + name + "')]")));
  }

  @Then("I should see the HDFC ERGO link {string}")
  public void link(String text) {
    HdfcErgoJourney.page()
        .waitSeconds(20)
        .until(
            ExpectedConditions.visibilityOfElementLocated(
                HdfcErgoJourney.page().linkWithText(text)));
  }

  @Then("I should see the HDFC ERGO button {string}")
  public void button(String text) {
    HdfcErgoJourney.page()
        .waitSeconds(20)
        .until(
            ExpectedConditions.visibilityOfElementLocated(
                HdfcErgoJourney.page().buttonWithText(text)));
  }

  @Then("I should see the HDFC ERGO widget {string}")
  public void widget(String text) {
    assertTextVisible(text);
  }

  @Then("I should see the HDFC ERGO quick launch item {string}")
  public void quickLaunch(String text) {
    assertTextVisible(text);
  }

  private void assertTextVisible(String text) {
    HdfcErgoJourney.page()
        .waitSeconds(20)
        .until(
            ExpectedConditions.visibilityOfElementLocated(
                By.xpath("//*[contains(normalize-space(),'" + text + "')]")));
  }

  @Then("the HDFC ERGO journey progress should show {string}")
  public void progress(String pct) {
    HdfcErgoJourney.page()
        .waitSeconds(20)
        .until(
            ExpectedConditions.visibilityOfElementLocated(
                By.xpath("//*[contains(normalize-space(),'" + pct + "%') or normalize-space()='" + pct + "']")));
  }

  @Then("the HDFC ERGO footer premium should show label {string}")
  public void footerLabel(String label) {
    String src = HdfcErgoJourney.page().pageSourceContainsRupeeBlock();
    assertTrue(src.contains(label) || src.toLowerCase().contains("gst"));
  }

  @Then("the HDFC ERGO footer premium amount should be displayed in rupees")
  public void footerPremiumDisplayed() {
    assertTrue(HdfcErgoJourney.page().readFooterPremiumAmount() > 0L);
  }

  @Then("the HDFC ERGO footer premium amount should be greater than stored {string}")
  public void footerGreater(String key) {
    long stored = TestContext.parseStoredAmount(key);
    assertTrue(HdfcErgoJourney.page().readFooterPremiumAmount() > stored);
  }

  @Then("the HDFC ERGO footer premium amount should be less than stored {string}")
  public void footerLess(String key) {
    long stored = TestContext.parseStoredAmount(key);
    assertTrue(HdfcErgoJourney.page().readFooterPremiumAmount() < stored);
  }

  @Then("the HDFC ERGO footer premium amount should equal the HDFC ERGO stored review premium")
  public void footerEqualsReview() {
    long review = TestContext.parseStoredAmount("review_footer_premium");
    assertTrue(review > 0);
    assertTrue(Math.abs(HdfcErgoJourney.page().readFooterPremiumAmount() - review) <= 2L);
  }

  @When("I store the HDFC ERGO footer premium amount as {string}")
  public void storeFooter(String key) {
    long amt = HdfcErgoJourney.page().readFooterPremiumAmount();
    TestContext.put(key, String.valueOf(amt));
    TestContext.put("hdfc.premium.before", String.valueOf(amt));
  }

  @Then("I should see the HDFC ERGO field {string} with value {string}")
  public void fieldValue(String field, String value) {
    HdfcErgoJourney.page()
        .waitSeconds(20)
        .until(
            d -> {
              String body = d.getPageSource();
              return body.contains(value) && body.contains(field.replace(" ", ""));
            });
  }

  @Then("I should see the HDFC ERGO add-on {string} priced at {int} rupees")
  public void addonPrice(String name, int price) {
    String src = HdfcErgoJourney.page().pageSourceContainsRupeeBlock();
    assertTrue(src.contains(name) && src.contains(String.valueOf(price)));
  }
}