import { test, expect } from "@playwright/test"

import { ADMIN, login } from "./helpers"

test.describe("@smoke dashboard", () => {
  test.beforeEach(async ({ page }) => {
    await login(page, ADMIN.email, ADMIN.password)
  })

  test("shows stat cards", async ({ page }) => {
    await expect(page.getByText("Total members")).toBeVisible()
    await expect(page.getByText("My workspaces")).toBeVisible()
  })
})