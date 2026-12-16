package com.sample3.qa.razorpay.support;

import static com.github.tomakehurst.wiremock.client.WireMock.aResponse;
import static com.github.tomakehurst.wiremock.client.WireMock.get;
import static com.github.tomakehurst.wiremock.client.WireMock.post;
import static com.github.tomakehurst.wiremock.client.WireMock.urlPathEqualTo;
import static com.github.tomakehurst.wiremock.core.WireMockConfiguration.wireMockConfig;

import com.github.tomakehurst.wiremock.WireMockServer;
import com.github.tomakehurst.wiremock.client.WireMock;
import com.sample3.qa.razorpay.TestContext;
import java.util.regex.Pattern;

public final class WireMockSupport {
  private static WireMockServer server;
  private static final Pattern PAN = Pattern.compile("^[A-Z]{5}\\d{4}[A-Z]$");
  private static final Pattern GST =
      Pattern.compile("^[0-9]{2}[A-Z]{5}\\d{4}[A-Z][1-9A-Z]Z[0-9A-Z]$");

  private WireMockSupport() {}

  public static synchronized void start() {
    if (server != null && server.isRunning()) {
      return;
    }
    int port = Integer.parseInt(System.getProperty("razorpay.wiremock.port", "8089"));
    server =
        new WireMockServer(
            wireMockConfig().port(port).usingFilesUnderClasspath("wiremock"));
    server.start();
    WireMock.configureFor("localhost", port);
    System.setProperty("razorpay.mockBaseUrl", "http://localhost:" + port);

    server.stubFor(
        get(urlPathEqualTo("/onboarding"))
            .willReturn(
                aResponse()
                    .withStatus(302)
                    .withHeader("Location", "/onboarding/index.html")));
    server.stubFor(
        get(urlPathEqualTo("/onboarding/index.html"))
            .willReturn(
                aResponse()
                    .withStatus(200)
                    .withHeader("Content-Type", "text/html; charset=utf-8")
                    .withBodyFile("onboarding/index.html")));
    server.stubFor(
        get(urlPathEqualTo("/onboarding/app.js"))
            .willReturn(
                aResponse()
                    .withStatus(200)
                    .withHeader("Content-Type", "application/javascript")
                    .withBodyFile("onboarding/app.js")));
    server.stubFor(
        get(urlPathEqualTo("/onboarding/styles.css"))
            .willReturn(
                aResponse()
                    .withStatus(200)
                    .withHeader("Content-Type", "text/css")
                    .withBodyFile("onboarding/styles.css")));

    server.stubFor(
        post(urlPathEqualTo("/api/v1/pan/validate"))
            .willReturn(
                aResponse()
                    .withStatus(200)
                    .withHeader("Content-Type", "application/json")
                    .withBody("{\"valid\":true}")));
    server.stubFor(
        post(urlPathEqualTo("/api/v1/gstin/validate"))
            .willReturn(
                aResponse()
                    .withStatus(200)
                    .withHeader("Content-Type", "application/json")
                    .withBody("{\"valid\":true}")));
    server.stubFor(
        post(urlPathEqualTo("/api/v1/ckyc/fetch"))
            .willReturn(
                aResponse()
                    .withStatus(200)
                    .withHeader("Content-Type", "application/json")
                    .withBodyFile("api/ckyc-business.json")));
    server.stubFor(
        post(urlPathEqualTo("/api/v1/otp/generate"))
            .willReturn(
                aResponse()
                    .withStatus(200)
                    .withHeader("Content-Type", "application/json")
                    .withBody("{\"sent\":true}")));
    server.stubFor(
        post(urlPathEqualTo("/api/v1/otp/verify"))
            .willReturn(
                aResponse()
                    .withStatus(200)
                    .withHeader("Content-Type", "application/json")
                    .withBody("{\"valid\":true}")));
  }

  public static boolean isPanValid(String pan) {
    return pan != null && PAN.matcher(pan.toUpperCase()).matches();
  }

  public static boolean isGstValid(String gst) {
    return gst != null && GST.matcher(gst.toUpperCase()).matches();
  }

  public static synchronized void stop() {
    if (server != null) {
      server.stop();
      server = null;
    }
  }

  public static String baseUrl() {
    return TestContext.mockBaseUrl();
  }
}