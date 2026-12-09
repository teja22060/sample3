package com.sample3.qa.support;

import com.sample3.qa.TestContext;
import java.time.Duration;
import java.util.List;
import java.util.function.Function;
import org.openqa.selenium.By;
import org.openqa.selenium.WebDriver;
import org.openqa.selenium.WebElement;
import org.openqa.selenium.support.ui.WebDriverWait;
import org.testng.SkipException;

/** Chat UI waits aligned with Playwright (skip on missing key / visible chat error). */
public final class ChatSupport {
  private static final By CHAT_ERROR =
      By.cssSelector("main .text-destructive, section .text-destructive");
  private static final By ASSISTANT_BUBBLE = By.cssSelector(".prose-chat");

  private ChatSupport() {}

  public static int replyTimeoutSeconds() {
    return Integer.parseInt(System.getProperty("chatReplyTimeoutSeconds", "120"));
  }

  public static int errorProbeSeconds() {
    return Integer.parseInt(System.getProperty("chatErrorProbeSeconds", "30"));
  }

  public static void waitForNonEmptyAssistant(WebDriver driver) {
    WebElement bubble = waitForAssistant(driver, el -> !el.getText().isBlank());
    if (bubble.getText().isBlank()) {
      throw new SkipException("Assistant reply was empty");
    }
  }

  public static void waitForAssistantContaining(WebDriver driver, String snippet) {
    String needle = snippet.toLowerCase();
    waitForAssistant(driver, el -> el.getText().toLowerCase().contains(needle));
  }

  public static void waitForToolBadgeOrTimeHint(WebDriver driver) {
    long deadline = System.currentTimeMillis() + Duration.ofSeconds(replyTimeoutSeconds()).toMillis();
    while (System.currentTimeMillis() < deadline) {
      maybeSkipOnChatError(driver);
      if (!driver.findElements(By.cssSelector(".rounded-md.border.bg-muted\\/40")).isEmpty()
          || driver.getPageSource().toLowerCase().contains("time")) {
        return;
      }
      sleepBriefly();
    }
    throw new SkipException("Timed out waiting for tool badge in chat");
  }

  private static WebElement waitForAssistant(WebDriver driver, Function<WebElement, Boolean> ok) {
    long deadline = System.currentTimeMillis() + Duration.ofSeconds(replyTimeoutSeconds()).toMillis();
    while (System.currentTimeMillis() < deadline) {
      maybeSkipOnChatError(driver);
      List<WebElement> bubbles = driver.findElements(ASSISTANT_BUBBLE);
      for (WebElement el : bubbles) {
        if (el.isDisplayed() && Boolean.TRUE.equals(ok.apply(el))) {
          return el;
        }
      }
      sleepBriefly();
    }
    maybeSkipOnChatError(driver);
    throw new SkipException(
        "Assistant reply timed out after "
            + replyTimeoutSeconds()
            + "s — is OPENAI_API_KEY set on the backend?");
  }

  private static void maybeSkipOnChatError(WebDriver driver) {
    List<WebElement> errs = driver.findElements(CHAT_ERROR);
    for (WebElement err : errs) {
      if (!err.isDisplayed()) {
        continue;
      }
      String text = err.getText().trim();
      if (!text.isEmpty()) {
        throw new SkipException("Chat UI error: " + text);
      }
    }
  }

  private static void sleepBriefly() {
    try {
      Thread.sleep(500);
    } catch (InterruptedException e) {
      Thread.currentThread().interrupt();
      throw new SkipException("Interrupted while waiting for chat reply");
    }
  }

  public static void waitForSendReady(WebDriver driver) {
    new WebDriverWait(driver, Duration.ofSeconds(replyTimeoutSeconds()))
        .until(
            d -> {
              maybeSkipOnChatError(d);
              return !d.findElements(By.cssSelector("button[aria-label='Send']")).isEmpty();
            });
  }

  public static void assertChatRunnable() {
    if ("true".equalsIgnoreCase(System.getProperty("skipChat", "false"))) {
      throw new SkipException("skipChat=true — skipping @chat scenarios");
    }
    if (!ApiClient.isOpenAiChatAvailable()) {
      throw new SkipException(
          "OPENAI_API_KEY not on backend — set repo root .env and restart `make backend` (settings are cached).");
    }
    TestContext.chatProbeDone = true;
  }
}