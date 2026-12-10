package com.workspaceauth.support;

import org.openqa.selenium.WebDriver;

public final class TestContext {
    private static final ThreadLocal<WebDriver> DRIVER = new ThreadLocal<>();
    private static String baseUrl = System.getProperty("uiBaseUrl", "http://localhost:5173");

    private TestContext() {}

    public static WebDriver driver() {
        return DRIVER.get();
    }

    public static void setDriver(WebDriver driver) {
        DRIVER.set(driver);
    }

    public static void clear() {
        WebDriver d = DRIVER.get();
        if (d != null) {
            d.quit();
        }
        DRIVER.remove();
    }

    public static String baseUrl() {
        return baseUrl;
    }
}