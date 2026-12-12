package com.sample3.qa.support;

import com.sample3.qa.TestContext;
import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.time.Duration;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/** Lightweight HTTP helpers for health checks and test data (no extra Maven deps). */
public final class ApiClient {
  private static final HttpClient HTTP =
      HttpClient.newBuilder()
          .version(HttpClient.Version.HTTP_1_1)
          .connectTimeout(Duration.ofSeconds(5))
          .build();

  private static final Pattern ACCESS_TOKEN = Pattern.compile("\"access_token\"\\s*:\\s*\"([^\"]+)\"");
  private static Boolean openAiConfiguredCache;

  private ApiClient() {}

  public static void waitForHealth(int attempts) {
    String url = TestContext.apiUrl() + "/api/health";
    RuntimeException last = null;
    for (int i = 0; i < attempts; i++) {
      try {
        HttpRequest req = HttpRequest.newBuilder(URI.create(url)).timeout(Duration.ofSeconds(3)).GET().build();
        HttpResponse<String> res = HTTP.send(req, HttpResponse.BodyHandlers.ofString());
        if (res.statusCode() == 200 && res.body().contains("\"status\"")) {
          return;
        }
      } catch (Exception e) {
        last = new RuntimeException(e);
      }
      sleep(500);
    }
    throw new RuntimeException("API health check failed: " + url, last);
  }

  public static boolean isOpenAiConfigured() {
    if (openAiConfiguredCache != null) {
      return openAiConfiguredCache;
    }
    try {
      HttpRequest req =
          HttpRequest.newBuilder(URI.create(TestContext.apiUrl() + "/api/health"))
              .timeout(Duration.ofSeconds(5))
              .GET()
              .build();
      HttpResponse<String> res = HTTP.send(req, HttpResponse.BodyHandlers.ofString());
      openAiConfiguredCache = res.body().contains("\"openai_configured\":true");
      return openAiConfiguredCache;
    } catch (Exception e) {
      openAiConfiguredCache = false;
      return false;
    }
  }

  public static String login(String email, String password) {
    String body =
        "{\"email\":\""
            + escapeJson(email)
            + "\",\"password\":\""
            + escapeJson(password)
            + "\"}";
    String json = postJson("/api/auth/login", body);
    Matcher m = ACCESS_TOKEN.matcher(json);
    if (!m.find()) {
      throw new IllegalStateException("No access_token in login response");
    }
    return m.group(1);
  }

  public static void assertSeededWorkspace(String workspaceName) {
    String token = login("admin@example.com", "Test@1234");
    String me = authedGet("/api/auth/me", token);
    if (!me.toLowerCase().contains(workspaceName.toLowerCase())) {
      throw new AssertionError("Expected seeded workspace " + workspaceName + " in /api/auth/me");
    }
  }

  public static String joinCodeForWorkspace(String workspaceName) {
    String token = login("admin@example.com", "Test@1234");
    String list = authedGet("/api/workspaces", token);
    String needle = "\"name\":\"" + workspaceName + "\"";
    int idx = list.indexOf(needle);
    if (idx < 0) {
      throw new IllegalStateException("Workspace not found: " + workspaceName);
    }
    String chunk = list.substring(idx, Math.min(list.length(), idx + 250));
    Matcher code = Pattern.compile("\"join_code\"\\s*:\\s*\"([^\"]+)\"").matcher(chunk);
    if (!code.find()) {
      throw new IllegalStateException("join_code not found for " + workspaceName);
    }
    return code.group(1);
  }

  private static String authedGet(String path, String token) {
    try {
      HttpRequest req =
          HttpRequest.newBuilder(URI.create(TestContext.apiUrl() + path))
              .timeout(Duration.ofSeconds(15))
              .header("Authorization", "Bearer " + token)
              .GET()
              .build();
      HttpResponse<String> res = HTTP.send(req, HttpResponse.BodyHandlers.ofString());
      if (res.statusCode() >= 400) {
        throw new IllegalStateException("GET " + path + " -> " + res.statusCode());
      }
      return res.body();
    } catch (Exception e) {
      throw new RuntimeException(e);
    }
  }

  private static String postJson(String path, String json) {
    try {
      HttpRequest req =
          HttpRequest.newBuilder(URI.create(TestContext.apiUrl() + path))
              .timeout(Duration.ofSeconds(15))
              .header("Content-Type", "application/json")
              .POST(HttpRequest.BodyPublishers.ofString(json))
              .build();
      HttpResponse<String> res = HTTP.send(req, HttpResponse.BodyHandlers.ofString());
      return res.body();
    } catch (Exception e) {
      throw new RuntimeException(e);
    }
  }

  private static String escapeJson(String s) {
    return s.replace("\\", "\\\\").replace("\"", "\\\"");
  }

  private static void sleep(long ms) {
    try {
      Thread.sleep(ms);
    } catch (InterruptedException e) {
      Thread.currentThread().interrupt();
    }
  }
}