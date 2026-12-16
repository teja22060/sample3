package com.sample3.qa.razorpay;

import com.fasterxml.jackson.databind.JsonNode;
import java.nio.file.Path;
import java.util.HashMap;
import java.util.Map;
import org.openqa.selenium.WebDriver;

public final class TestContext {
  private static final ThreadLocal<WebDriver> DRIVER = new ThreadLocal<>();
  private static final ThreadLocal<Map<String, String>> VARS = ThreadLocal.withInitial(HashMap::new);
  private static final ThreadLocal<JsonNode> MOCK_ROOT = new ThreadLocal<>();
  private static final ThreadLocal<String> ENTITY_KEY = new ThreadLocal<>();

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

  public static void put(String key, String value) {
    VARS.get().put(key, value);
  }

  public static String get(String key) {
    return VARS.get().get(key);
  }

  public static void clearScenario() {
    VARS.get().clear();
    ENTITY_KEY.remove();
  }

  public static void setMockRoot(JsonNode root) {
    MOCK_ROOT.set(root);
  }

  public static JsonNode mockRoot() {
    return MOCK_ROOT.get();
  }

  public static void setEntityKey(String key) {
    ENTITY_KEY.set(key);
    put("entityKey", key);
  }

  public static String entityKey() {
    return ENTITY_KEY.get();
  }

  public static String mockBaseUrl() {
    return System.getProperty("razorpay.mockBaseUrl", "http://localhost:8089").replaceAll("/$", "");
  }

  public static Path mockDataRoot() {
    String prop = System.getProperty("razorpay.mockDataRoot");
    if (prop != null && !prop.isBlank()) {
      return Path.of(prop).toAbsolutePath().normalize();
    }
    return Path.of("../../features/razorpay_onboarding/mock_data").toAbsolutePath().normalize();
  }

  public static boolean headless() {
    return !"false".equalsIgnoreCase(System.getProperty("headless", "true").trim());
  }
}