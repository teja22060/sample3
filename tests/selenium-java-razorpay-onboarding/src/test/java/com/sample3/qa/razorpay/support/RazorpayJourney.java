package com.sample3.qa.razorpay.support;

import com.fasterxml.jackson.databind.JsonNode;
import com.sample3.qa.razorpay.TestContext;
import com.sample3.qa.razorpay.pages.OnboardingMockPage;
import java.io.IOException;

public final class RazorpayJourney {
  private RazorpayJourney() {}

  public static OnboardingMockPage page() {
    return OnboardingMockPage.get();
  }

  public static void openAuth() {
    page().openRoute("auth");
  }

  public static JsonNode entity() throws IOException {
    String key = TestContext.entityKey();
    if (key == null) {
      key = "private_limited";
    }
    return MockDataLoader.entity(key);
  }

  public static void navigateToEntityStep(String route) {
    page().openRoute(route);
  }
}