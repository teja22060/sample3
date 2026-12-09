import { expect, test } from "./fixtures/test"
import { ADMIN, MEMBER, login } from "./fixtures/auth"

test.describe("Workspace join code @smoke", () => {
  test("admin sees join code controls", async ({ page }) => {
    await login(page, ADMIN.email, ADMIN.password)
    await page.goto("/workspace")
    await expect(page.getByRole("heading", { name: "Workspace" })).toBeVisible()
    await expect(page.getByRole("button", { name: "Copy" })).toBeVisible()
    await expect(page.getByRole("button", { name: "Regenerate join code" })).toBeVisible()
  })

  test("member cannot access workspace settings", async ({ page }) => {
    await login(page, MEMBER.email, MEMBER.password)
    await page.goto("/workspace")
    await expect(page).toHaveURL(/\/dashboard/)
  })
})