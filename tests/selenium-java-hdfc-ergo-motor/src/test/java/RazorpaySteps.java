package com.inglodia.razorpay-testing.qa.steps;

import io.cucumber.java.en.Given;
import io.cucumber.java.en.When;
import io.cucumber.java.en.Then;

public class RazorpaySteps {

    @Given("I am on the home page")
    public void iAmOnTheHomePage() {
        System.out.println("I am on the home page");

        ExpectedConditions.elementToBeClickable(By.xpath("//button[contains(text(),'Login')]")).click();
    }
}