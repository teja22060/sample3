package com.workspaceauth.pages;

import com.workspaceauth.support.TestContext;
import org.openqa.selenium.By;
import org.openqa.selenium.JavascriptExecutor;
import org.openqa.selenium.WebDriver;
import org.openqa.selenium.WebElement;
import org.openqa.selenium.support.ui.ExpectedConditions;
import org.openqa.selenium.support.ui.WebDriverWait;

import java.time.Duration;

public class LoginPage {
    private final WebDriver driver;
    private final WebDriverWait wait;

    public LoginPage() {
        this.driver = TestContext.driver();
        this.wait = new WebDriverWait(driver, Duration.ofSeconds(20));
    }

    public void open() {
        driver.get(TestContext.baseUrl() + "/login");
    }

    public void login(String email, String password) {
        open();
        fillLogin(email, password);
        wait.until(ExpectedConditions.urlContains("/dashboard"));
    }

    public void fillLogin(String email, String password) {
        setReactInput("[data-testid='login-email']", email);
        setReactInput("[data-testid='login-password']", password);
        wait.until(ExpectedConditions.elementToBeClickable(By.cssSelector("[data-testid='login-submit']")))
                .click();
        wait.until(
                d ->
                        d.getCurrentUrl().contains("/dashboard")
                                || !d.findElements(By.cssSelector("[data-testid='login-error']")).isEmpty());
    }

  /** React controlled inputs ignore clear()/sendKeys-only updates; dispatch input events like a real user. */
    private void setReactInput(String css, String value) {
        WebElement el = wait.until(ExpectedConditions.visibilityOfElementLocated(By.cssSelector(css)));
        ((JavascriptExecutor) driver)
                .executeScript(
                        "const el = arguments[0]; const v = arguments[1];"
                                + " const desc = Object.getOwnPropertyDescriptor("
                                + " window.HTMLInputElement.prototype, 'value');"
                                + " desc.set.call(el, v);"
                                + " el.dispatchEvent(new Event('input', { bubbles: true }));"
                                + " el.dispatchEvent(new Event('change', { bubbles: true }));",
                        el,
                        value);
    }

    public boolean loginErrorVisible() {
        try {
            wait.until(ExpectedConditions.visibilityOfElementLocated(By.cssSelector("[data-testid='login-error']")));
            return true;
        } catch (org.openqa.selenium.TimeoutException e) {
            return false;
        }
    }
}