import { test, expect } from "@playwright/test"

import { ADMIN, MEMBER, login } from "./helpers"

test.describe("@smoke rbac", () => {
  test("member cannot access users page", async ({ page }) => {
    await login(page, MEMBER.email, MEMBER.password)
    await page.goto("/users")
    await expect(page).toHaveURL(/\/dashboard/)
    await expect(page.getByRole("heading", { name: "Dashboard" })).toBeVisible()
  })

  test("admin opens users page", async ({ page }) => {
    await login(page, ADMIN.email, ADMIN.password)
    await page.goto("/users")
    await expect(page.getByRole("heading", { name: "Users" })).toBeVisible()
    await expect(page.getByText("Workspace members", { exact: true })).toBeVisible()
  })
})