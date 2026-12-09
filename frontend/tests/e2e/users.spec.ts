import { expect, test } from "./fixtures/test"
import { ADMIN, MEMBER, login } from "./fixtures/auth"

test.describe("Users page @smoke", () => {
  test("admin sees members table", async ({ page }) => {
    await login(page, ADMIN.email, ADMIN.password)
    await page.goto("/users")
    await expect(page.getByRole("heading", { name: "Users" })).toBeVisible()
    await expect(page.getByText("user@example.com")).toBeVisible()
  })

  test("member redirected from users", async ({ page }) => {
    await login(page, MEMBER.email, MEMBER.password)
    await page.goto("/users")
    await expect(page).toHaveURL(/\/dashboard/)
  })
})