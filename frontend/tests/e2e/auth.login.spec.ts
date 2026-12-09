// TC-AUTH-001..004 — features/auth/login.feature @smoke
import { expect, test } from "./fixtures/test"
import { ADMIN, MEMBER, clearSession, login } from "./fixtures/auth"

test.describe("Sign in @smoke", () => {
  test("admin signs in with valid credentials", async ({ page }) => {
    await login(page, ADMIN.email, ADMIN.password)
    await expect(page.getByRole("heading", { name: "Dashboard" })).toBeVisible()
    await expect(page.getByRole("navigation").getByRole("link", { name: "Users" })).toBeVisible()
    await expect(page.getByRole("navigation").getByRole("link", { name: "Workspace" })).toBeVisible()
    const token = await page.evaluate(() => localStorage.getItem("wa_token"))
    expect(token).toBeTruthy()
  })

  test("member signs in without admin nav", async ({ page }) => {
    await login(page, MEMBER.email, MEMBER.password)
    await expect(page.getByRole("heading", { name: "Dashboard" })).toBeVisible()
    await expect(page.getByRole("navigation").getByRole("link", { name: "Users" })).toHaveCount(0)
    await expect(page.getByRole("navigation").getByRole("link", { name: "Workspace" })).toHaveCount(0)
  })

  test("invalid password shows error", async ({ page }) => {
    await clearSession(page)
    await page.goto("/login")
    await page.locator("#email").fill(ADMIN.email)
    await page.locator("#password").fill("wrong-password")
    await page.getByRole("button", { name: "Sign in" }).click()
    await expect(page).toHaveURL(/\/login/)
    await expect(page.locator(".text-destructive")).toContainText(/invalid|unauthorized/i)
    const token = await page.evaluate(() => localStorage.getItem("wa_token"))
    expect(token).toBeFalsy()
  })

  test("links to register", async ({ page }) => {
    await clearSession(page)
    await page.goto("/login")
    await page.getByRole("link", { name: "Create one" }).click()
    await expect(page).toHaveURL(/\/register/)
    await expect(page.locator('[data-slot="card-title"]', { hasText: "Create account" })).toBeVisible()
  })
})