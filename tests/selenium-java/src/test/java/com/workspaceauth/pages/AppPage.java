package com.workspaceauth.pages;

import com.workspaceauth.support.TestContext;
import org.openqa.selenium.By;
import org.openqa.selenium.WebDriver;
import org.openqa.selenium.support.ui.ExpectedConditions;
import org.openqa.selenium.support.ui.WebDriverWait;

import java.time.Duration;

public class AppPage {
    private final WebDriver driver;
    private final WebDriverWait wait;

    public AppPage() {
        this.driver = TestContext.driver();
        this.wait = new WebDriverWait(driver, Duration.ofSeconds(20));
    }

    public boolean onDashboard() {
        try {
            wait.until(
                    d ->
                            d.getCurrentUrl().contains("/dashboard")
                                    && !d.findElements(By.cssSelector("[data-testid='dashboard-heading']"))
                                            .isEmpty());
            return true;
        } catch (org.openqa.selenium.TimeoutException e) {
            return false;
        }
    }

    public void openPath(String path) {
        driver.get(TestContext.baseUrl() + path);
        wait.until(
                d ->
                        d.getCurrentUrl().contains("/dashboard")
                                || d.getCurrentUrl().contains(path)
                                || d.getCurrentUrl().contains("/login"));
    }

    public void clickNav(String linkText) {
        driver.findElement(By.xpath("//nav[@data-testid='app-nav']//a[contains(.,'" + linkText + "')]")).click();
    }

    public boolean navLinkVisible(String linkText) {
        return !driver.findElements(
                By.xpath("//nav[@data-testid='app-nav']//a[contains(.,'" + linkText + "')]")
        ).isEmpty();
    }

    public void logout() {
        driver.findElement(By.cssSelector("[data-testid='profile-menu']")).click();
        wait.until(ExpectedConditions.elementToBeClickable(By.cssSelector("[data-testid='logout']"))).click();
        wait.until(ExpectedConditions.urlContains("/login"));
    }

    public void joinInvalidCode(String code) {
        driver.findElement(By.cssSelector("[data-testid='join-code-input']")).sendKeys(code);
        driver.findElement(By.cssSelector("[data-testid='join-workspace-submit']")).click();
    }

    public boolean shellErrorVisible() {
        return !driver.findElements(By.cssSelector("[data-testid='shell-error']")).isEmpty();
    }

    public void createWorkspace(String name) {
        driver.findElement(By.cssSelector("[data-testid='create-workspace-input']")).sendKeys(name);
        driver.findElement(By.cssSelector("button[aria-label='Create workspace']")).click();
        wait.until(ExpectedConditions.urlContains("/dashboard"));
    }
}