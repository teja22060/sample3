package com.sample3.qa.hdfc;

import java.util.HashMap;
import java.util.Map;
import org.openqa.selenium.WebDriver;

public final class TestContext {
  private static final ThreadLocal<WebDriver> DRIVER = new ThreadLocal<>();
  private static final ThreadLocal<Map<String, String>> VARS = ThreadLocal.withInitial(HashMap::new);

  private TestContext() {}

  public static WebDriver driver() {
    return DRIVER.get();
  }

  public static void setDriver(WebDriver driver) {
    DRIVER.set(driver);
  }

  public static void removeDriver() {
    DRIVER.remove();
  }

  public static String get(String key) {
    return VARS.get().get(key);
  }

  public static void put(String key, String value) {
    VARS.get().put(key, value);
  }

  public static void clearScenario() {
    VARS.get().clear();
  }

  public static String motorBaseUrl() {
    return System.getProperty("motorBaseUrl", "https://motor.hdfcergo.com").replaceAll("/$", "");
  }

  public static boolean hdfcErgoUat() {
    return "true".equalsIgnoreCase(System.getProperty("hdfcErgo.uat", "false").trim());
  }

  public static long parseStoredAmount(String key) {
    String v = get(key);
    if (v == null || v.isBlank()) {
      return 0L;
    }
    return Long.parseLong(v.replaceAll("[^0-9]", ""));
  }

  public static boolean headless() {
    String v = System.getProperty("headless", "false");
    if (v == null || v.isBlank()) {
      return false;
    }
    return !"false".equalsIgnoreCase(v.trim());
  }
}