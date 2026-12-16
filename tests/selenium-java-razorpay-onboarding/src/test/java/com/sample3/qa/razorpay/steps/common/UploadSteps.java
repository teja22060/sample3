package com.sample3.qa.razorpay.steps.common;

import static org.testng.Assert.assertFalse;
import static org.testng.Assert.assertTrue;

import com.sample3.qa.razorpay.support.MockDataLoader;
import com.sample3.qa.razorpay.support.RazorpayJourney;
import io.cucumber.java.en.Then;
import io.cucumber.java.en.When;
import java.io.IOException;
import org.openqa.selenium.By;

public class UploadSteps {

  @When("I upload placeholder file {string} from mock documents")
  public void upload(String key) throws IOException {
    RazorpayJourney.page().uploadTo(key, MockDataLoader.uploadFile(key));
  }

  @When("I upload placeholder file {string} from mock documents to {string}")
  public void uploadToField(String key, String ignoredLabel) throws IOException {
    upload(key);
  }

  @When("I upload placeholder file {string} from mock documents as signatory PAN")
  public void uploadSignatory(String key) throws IOException {
    RazorpayJourney.page().openRoute("signatory-pan-upload");
    upload(key);
  }

  @When("I upload placeholder file {string} from mock documents as board resolution")
  public void uploadBoard(String key) throws IOException {
    RazorpayJourney.page().openRoute("board");
    upload(key);
  }

  @When("I upload placeholder file {string} from mock documents as identity proof")
  public void uploadIdentity(String key) throws IOException {
    upload(key);
  }

  @When("I upload placeholder file {string} from mock documents only")
  public void uploadOnly(String key) throws IOException {
    RazorpayJourney.page().openRoute("documents");
    upload(key);
  }

  @Then("Razorpay should show upload success for placeholder {string}")
  public void uploadSuccess(String key) throws IOException {
    String filename = MockDataLoader.uploadFile(key).getFileName().toString();
    assertTrue(RazorpayJourney.page().pageContains("Uploaded " + filename));
  }

  @Then("Razorpay should reject upload exceeding {int} MB for business PAN")
  public void rejectPanSize(int mb) {
    assertTrue(RazorpayJourney.page().pageContains("exceeds " + mb));
  }

  @Then("Razorpay should reject upload exceeding {int} MB for MOA")
  public void rejectMoa(int mb) {
    assertTrue(RazorpayJourney.page().pageContains("exceeds " + mb));
  }

  @Then("Razorpay should reject upload exceeding {int} MB for AOA")
  public void rejectAoa(int mb) {
    rejectMoa(mb);
  }

  @Then("Razorpay should reject upload exceeding {int} MB for signatory PAN")
  public void rejectSignatory(int mb) {
    rejectPanSize(mb);
  }

  @Then("Razorpay should reject upload exceeding {int} MB for board resolution")
  public void rejectBoard(int mb) {
    rejectMoa(mb);
  }

  @Then("Razorpay should reject upload with format error for business PAN")
  public void rejectPanFormat() {
    assertTrue(RazorpayJourney.page().pageContains("Invalid format"));
  }

  @Then("Razorpay should reject MOA upload with format error")
  public void rejectMoaFormat() {
    rejectPanFormat();
  }

  @Then("Razorpay should not show text {string}")
  public void notShow(String text) {
    assertFalse(RazorpayJourney.page().pageContains(text));
  }

  @Then("Razorpay should prevent continue until MOA is uploaded")
  public void preventMoa() {
    assertTrue(RazorpayJourney.page().pageContains("MOA and AOA required"));
  }
}