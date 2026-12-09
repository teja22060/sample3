package com.sample3.qa;

import org.openqa.selenium.WebDriver;

public final class TestContext {
  public static WebDriver driver;
  public static String baseUrl = System.getProperty("baseUrl", "http://127.0.0.1:5173");
  public static String newUserEmail;
  public static String knownJoinCode = "ACME2024";
  /** Cached result of server OpenAI probe for this JVM. */
  public static Boolean openAiChatAvailable;
  public static boolean chatProbeDone;

  private TestContext() {}
}