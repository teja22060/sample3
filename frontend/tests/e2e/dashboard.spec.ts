import { expect, test } from "./fixtures/test"
import { ADMIN, MEMBER, login } from "./fixtures/auth"

test.describe("Dashboard @smoke", () => {
  test("admin sees stat cards", async ({ page }) => {
    await login(page, ADMIN.email, ADMIN.password)
    await expect(page.getByText("Total members")).toBeVisible()
    await expect(page.getByText("Recent members")).toBeVisible()
  })

  test("member sees dashboard", async ({ page }) => {
    await login(page, MEMBER.email, MEMBER.password)
    await expect(page.getByRole("heading", { name: "Dashboard" })).toBeVisible()
    await expect(page.getByText("Total members")).toBeVisible()
  })
})