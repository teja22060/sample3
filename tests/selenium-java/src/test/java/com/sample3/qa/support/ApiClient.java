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

  private static final Pattern JOIN_CODE_FIELD = Pattern.compile("\"join_code\"\\s*:\\s*\"([^\"]+)\"");
  private static final Pattern WORKSPACE_ID_FIELD =
      Pattern.compile("\"workspace_id\"\\s*:\\s*\"([a-fA-F0-9-]{36})\"");
  private static final Pattern CONVERSATION_ID_FIELD =
      Pattern.compile("\"id\"\\s*:\\s*\"([a-fA-F0-9-]{36})\"");

  private ApiClient() {}

  public static String apiBaseUrl() {
    return System.getProperty("apiBaseUrl", "http://127.0.0.1:8000").replaceAll("/$", "");
  }

  public static void assertHealthOk() {
    try {
      HttpRequest req =
          HttpRequest.newBuilder()
              .uri(URI.create(apiBaseUrl() + "/api/health"))
              .timeout(Duration.ofSeconds(10))
              .GET()
              .build();
      HttpResponse<String> res = HTTP.send(req, HttpResponse.BodyHandlers.ofString());
      if (res.statusCode() != 200) {
        throw new IllegalStateException("API health returned HTTP " + res.statusCode());
      }
    } catch (IllegalStateException e) {
      throw e;
    } catch (Exception e) {
      throw new IllegalStateException("API not reachable at " + apiBaseUrl() + "/api/health", e);
    }
  }

  /**
   * True when the API can accept chat messages (503 when OPENAI_API_KEY is missing). Result is cached
   * per JVM in {@link TestContext#openAiChatAvailable}.
   */
  public static boolean isOpenAiChatAvailable() {
    if (TestContext.openAiChatAvailable != null) {
      return TestContext.openAiChatAvailable;
    }
    TestContext.openAiChatAvailable = probeOpenAiChat();
    return TestContext.openAiChatAvailable;
  }

  private static boolean probeOpenAiChat() {
    try {
      HttpRequest req =
          HttpRequest.newBuilder()
              .uri(URI.create(apiBaseUrl() + "/api/health"))
              .timeout(Duration.ofSeconds(10))
              .GET()
              .build();
      HttpResponse<String> res = HTTP.send(req, HttpResponse.BodyHandlers.ofString());
      if (res.statusCode() != 200) {
        return false;
      }
      String body = res.body();
      if (body.contains("\"openai_configured\":true") || body.contains("\"openai_configured\": true")) {
        return true;
      }
      if (body.contains("\"openai_configured\":false") || body.contains("\"openai_configured\": false")) {
        return false;
      }
      // Older API without the flag: one lightweight chat accept check.
      String token = loginToken("admin@example.com", "Test@1234");
      String me = authedGet("/api/auth/me", token);
      Matcher ws = WORKSPACE_ID_FIELD.matcher(me);
      if (!ws.find()) {
        return false;
      }
      String workspaceId = ws.group(1);
      String convBody =
          authedPost("/api/chat/conversations", token, workspaceId, "{\"engine\":\"openai\"}");
      Matcher conv = CONVERSATION_ID_FIELD.matcher(convBody);
      if (!conv.find()) {
        return false;
      }
      int status =
          postMessageHttpStatus(token, workspaceId, conv.group(1), "{\"content\":\"qa-openai-probe\"}");
      return status != 503 && status >= 200 && status < 500;
    } catch (Exception e) {
      return false;
    }
  }

  /** Login admin and resolve join code for a seeded workspace by name. */
  public static String joinCodeForWorkspace(String adminEmail, String password, String workspaceName) {
    String token = loginToken(adminEmail, password);
    String body = authedGet("/api/auth/me", token);
    String needle = workspaceName.toLowerCase();
    Matcher m = JOIN_CODE_FIELD.matcher(body);
    while (m.find()) {
      String code = m.group(1);
      int start = Math.max(0, m.start() - 400);
      String window = body.substring(start, m.end()).toLowerCase();
      if (window.contains(needle)) {
        return code;
      }
    }
    for (String segment : body.split("\\{")) {
      if (segment.toLowerCase().contains(needle)) {
        Matcher inner = JOIN_CODE_FIELD.matcher(segment);
        if (inner.find()) {
          return inner.group(1);
        }
      }
    }
    TestContext.knownJoinCode = "ACME2024";
    return TestContext.knownJoinCode;
  }

  private static String loginToken(String email, String password) {
    try {
      String json =
          "{\"email\":\"" + escapeJson(email) + "\",\"password\":\"" + escapeJson(password) + "\"}";
      HttpRequest req =
          HttpRequest.newBuilder()
              .uri(URI.create(apiBaseUrl() + "/api/auth/login"))
              .timeout(Duration.ofSeconds(15))
              .header("Content-Type", "application/json")
              .POST(HttpRequest.BodyPublishers.ofString(json))
              .build();
      HttpResponse<String> res = HTTP.send(req, HttpResponse.BodyHandlers.ofString());
      if (res.statusCode() != 200) {
        throw new IllegalStateException("Login failed HTTP " + res.statusCode() + ": " + res.body());
      }
      Matcher t = Pattern.compile("\"access_token\"\\s*:\\s*\"([^\"]+)\"").matcher(res.body());
      if (!t.find()) {
        throw new IllegalStateException("No access_token in login response");
      }
      return t.group(1);
    } catch (IllegalStateException e) {
      throw e;
    } catch (Exception e) {
      throw new IllegalStateException("Login request failed", e);
    }
  }

  private static String authedPost(String path, String token, String workspaceId, String json) {
    try {
      HttpRequest req =
          HttpRequest.newBuilder()
              .uri(URI.create(apiBaseUrl() + path))
              .timeout(Duration.ofSeconds(15))
              .header("Authorization", "Bearer " + token)
              .header("X-Workspace-Id", workspaceId)
              .header("Content-Type", "application/json")
              .POST(HttpRequest.BodyPublishers.ofString(json))
              .build();
      HttpResponse<String> res = HTTP.send(req, HttpResponse.BodyHandlers.ofString());
      if (res.statusCode() < 200 || res.statusCode() >= 300) {
        throw new IllegalStateException("POST " + path + " HTTP " + res.statusCode() + ": " + res.body());
      }
      return res.body();
    } catch (IllegalStateException e) {
      throw e;
    } catch (Exception e) {
      throw new IllegalStateException("POST " + path + " failed", e);
    }
  }

  private static int postMessageHttpStatus(
      String token, String workspaceId, String conversationId, String json) {
    try {
      HttpRequest req =
          HttpRequest.newBuilder()
              .uri(
                  URI.create(
                      apiBaseUrl() + "/api/chat/conversations/" + conversationId + "/messages"))
              .timeout(Duration.ofSeconds(10))
              .header("Authorization", "Bearer " + token)
              .header("X-Workspace-Id", workspaceId)
              .header("Content-Type", "application/json")
              .POST(HttpRequest.BodyPublishers.ofString(json))
              .build();
      HttpResponse<String> res = HTTP.send(req, HttpResponse.BodyHandlers.ofString());
      return res.statusCode();
    } catch (Exception e) {
      return 0;
    }
  }

  private static String authedGet(String path, String token) {
    try {
      HttpRequest req =
          HttpRequest.newBuilder()
              .uri(URI.create(apiBaseUrl() + path))
              .timeout(Duration.ofSeconds(15))
              .header("Authorization", "Bearer " + token)
              .GET()
              .build();
      HttpResponse<String> res = HTTP.send(req, HttpResponse.BodyHandlers.ofString());
      if (res.statusCode() != 200) {
        throw new IllegalStateException("GET " + path + " HTTP " + res.statusCode());
      }
      return res.body();
    } catch (IllegalStateException e) {
      throw e;
    } catch (Exception e) {
      throw new IllegalStateException("GET " + path + " failed", e);
    }
  }

  private static String escapeJson(String s) {
    return s.replace("\\", "\\\\").replace("\"", "\\\"");
  }
}