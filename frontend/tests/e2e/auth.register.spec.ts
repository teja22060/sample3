import { expect, test } from "./fixtures/test"
import { clearSession } from "./fixtures/auth"

test.describe("Register @regression", () => {
  test("registers with unique email", async ({ page }) => {
    const email = `qa+${Date.now()}@example.com`
    await clearSession(page)
    await page.goto("/register")
    await page.locator("#full_name").fill("QA Tester")
    await page.locator("#email").fill(email)
    await page.locator("#password").fill("Test@1234")
    await page.locator("#workspace").fill("QA Workspace")
    await page.getByRole("button", { name: "Create account" }).click()
    await expect(page).toHaveURL(/\/dashboard/)
    await expect(page.getByRole("heading", { name: "Dashboard" })).toBeVisible()
  })
})