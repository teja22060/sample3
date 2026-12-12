package com.sample3.qa;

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

  public static String baseUrl() {
    return System.getProperty("baseUrl", "http://127.0.0.1:5173").replaceAll("/$", "");
  }

  public static String apiUrl() {
    return System.getProperty("apiUrl", "http://127.0.0.1:8000").replaceAll("/$", "");
  }

  /** Default headed browser; pass {@code -Dheadless=true} for CI. */
  public static boolean headless() {
    String v = System.getProperty("headless", "false");
    if (v == null || v.isBlank()) {
      return false;
    }
    return !"false".equalsIgnoreCase(v.trim());
  }
}