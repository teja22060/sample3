package com.sample3.qa.support;

import com.sample3.qa.TestContext;
import java.time.Duration;
import java.util.List;
import org.openqa.selenium.By;
import org.openqa.selenium.JavascriptExecutor;
import org.openqa.selenium.WebDriver;
import org.openqa.selenium.WebElement;
import org.openqa.selenium.support.ui.ExpectedConditions;
import org.openqa.selenium.support.ui.WebDriverWait;
import org.testng.SkipException;

/** Chat UI waits; skips @chat scenarios when OpenAI is not configured on the API. */
public final class ChatSupport {
  private static final By CHAT_MAIN_ERROR =
      By.xpath("//section[contains(@class,'flex-col')]//p[contains(@class,'text-destructive')]");

  private ChatSupport() {}

  public static void requireOpenAi() {
    if (!ApiClient.isOpenAiConfigured()) {
      throw new SkipException("OPENAI_API_KEY not configured on API — skipping @chat scenario");
    }
  }

  public static int replyTimeoutSeconds() {
    String raw = System.getProperty("chat.replyTimeoutSeconds", "120");
    if (raw == null || raw.isBlank()) {
      return 120;
    }
    return Integer.parseInt(raw.trim());
  }

  public static void waitForNonEmptyAssistant(WebDriver driver) {
    long deadline = System.currentTimeMillis() + Duration.ofSeconds(replyTimeoutSeconds()).toMillis();
    while (System.currentTimeMillis() < deadline) {
      maybeSkipOnChatError(driver);
      List<WebElement> bubbles = driver.findElements(By.cssSelector(".prose-chat"));
      for (WebElement bubble : bubbles) {
        String text = bubble.getText().trim();
        if (!text.isEmpty() && !text.contains("animate-spin")) {
          return;
        }
      }
      sleep(400);
    }
    throw new AssertionError("Timed out waiting for non-empty assistant reply");
  }

  public static void waitForStreamingComplete(WebDriver driver) {
    long deadline = System.currentTimeMillis() + Duration.ofSeconds(replyTimeoutSeconds()).toMillis();
    while (System.currentTimeMillis() < deadline) {
      maybeSkipOnChatError(driver);
      if (driver.findElements(By.cssSelector("[aria-label='Stop']")).isEmpty()
          && driver.findElements(By.cssSelector(".prose-chat .animate-spin")).isEmpty()) {
        return;
      }
      sleep(300);
    }
    throw new AssertionError("Timed out waiting for chat streaming to complete");
  }

  private static final By CHAT_TEXTAREA = By.cssSelector("textarea[placeholder*='Message']");
  private static final By CHAT_SEND = By.cssSelector("[aria-label='Send']");

  /** React-controlled textarea: DOM sendKeys alone does not update React state. */
  public static void composeAndSend(WebDriver driver, String message) {
    WebDriverWait wait = new WebDriverWait(driver, Duration.ofSeconds(20));
    WebElement area = wait.until(ExpectedConditions.visibilityOfElementLocated(CHAT_TEXTAREA));
    area.click();
    setReactTextareaValue(driver, area, message);
    WebElement send = wait.until(ExpectedConditions.elementToBeClickable(CHAT_SEND));
    send.click();
    wait.until(
        ExpectedConditions.visibilityOfElementLocated(
            By.xpath(
                "//div[contains(@class,'bg-primary') and contains(@class,'text-primary-foreground') and contains(.,'"
                    + escapeXpathLiteral(message.substring(0, Math.min(20, message.length())))
                    + "')]")));
  }

  private static void setReactTextareaValue(WebDriver driver, WebElement textarea, String value) {
    JavascriptExecutor js = (JavascriptExecutor) driver;
    js.executeScript(
        "const el = arguments[0]; const val = arguments[1];"
            + "const setter = Object.getOwnPropertyDescriptor("
            + "window.HTMLTextAreaElement.prototype, 'value').set;"
            + "setter.call(el, val);"
            + "el.dispatchEvent(new Event('input', { bubbles: true }));"
            + "el.dispatchEvent(new Event('change', { bubbles: true }));",
        textarea,
        value);
  }

  private static String escapeXpathLiteral(String fragment) {
    if (!fragment.contains("'")) {
      return fragment;
    }
    return fragment.replace("'", "', \"'\", '");
  }

  public static void waitForToolBadge(WebDriver driver) {
    long deadline = System.currentTimeMillis() + Duration.ofSeconds(replyTimeoutSeconds()).toMillis();
    while (System.currentTimeMillis() < deadline) {
      maybeSkipOnChatError(driver);
      if (!driver.findElements(By.cssSelector(".rounded-md.border.bg-muted\\/40")).isEmpty()) {
        return;
      }
      sleep(400);
    }
    throw new AssertionError("Timed out waiting for tool badge");
  }

  private static void maybeSkipOnChatError(WebDriver driver) {
    List<WebElement> errs = driver.findElements(CHAT_MAIN_ERROR);
    for (WebElement err : errs) {
      String t = err.getText().trim();
      if (!t.isEmpty() && (t.contains("API key") || t.contains("OpenAI") || t.contains("401"))) {
        throw new SkipException("Chat error on UI: " + t);
      }
    }
  }

  private static void sleep(long ms) {
    try {
      Thread.sleep(ms);
    } catch (InterruptedException e) {
      Thread.currentThread().interrupt();
    }
  }
}