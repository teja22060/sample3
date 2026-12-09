import { expect, test } from "./fixtures/test"
import { ADMIN, login } from "./fixtures/auth"

test.describe("Logout @smoke", () => {
  test("admin logs out", async ({ page }) => {
    await login(page, ADMIN.email, ADMIN.password)
    await page.getByRole("button", { name: "Profile menu" }).click()
    await page.getByRole("menuitem", { name: "Logout" }).click()
    await expect(page).toHaveURL(/\/login/)
    await expect(page.locator('[data-slot="card-title"]', { hasText: "Sign in" })).toBeVisible()
    const token = await page.evaluate(() => localStorage.getItem("wa_token"))
    expect(token).toBeFalsy()
  })
})