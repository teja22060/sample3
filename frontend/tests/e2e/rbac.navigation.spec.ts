import { expect, test } from "./fixtures/test"
import { ADMIN, MEMBER, login } from "./fixtures/auth"

test.describe("RBAC navigation @smoke", () => {
  test("admin sees full nav", async ({ page }) => {
    await login(page, ADMIN.email, ADMIN.password)
    const nav = page.getByRole("navigation")
    await expect(nav.getByRole("link", { name: "Users" })).toBeVisible()
    await expect(nav.getByRole("link", { name: "Workspace" })).toBeVisible()
  })

  test("member has no admin links", async ({ page }) => {
    await login(page, MEMBER.email, MEMBER.password)
    const nav = page.getByRole("navigation")
    await expect(nav.getByRole("link", { name: "Users" })).toHaveCount(0)
    await expect(nav.getByRole("link", { name: "Workspace" })).toHaveCount(0)
  })
})