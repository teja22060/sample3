package com.sample3.qa.steps;

import com.sample3.qa.pages.ChatPage;
import io.cucumber.java.en.Then;
import io.cucumber.java.en.When;

public class ChatSteps {

  private final ChatPage chatPage = new ChatPage();

  @When("I open the chat page in the browser")
  public void openChat() {
    chatPage.open();
  }

  @Then("I should see the new chat button")
  public void shouldSeeNewChat() {
    chatPage.waitForShell();
  }
}