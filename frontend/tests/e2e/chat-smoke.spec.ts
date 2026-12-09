import { test, expect } from "@playwright/test"

import { ADMIN, login } from "./helpers"

test.describe("@smoke @chat", () => {
  test.beforeEach(async ({ page }) => {
    await login(page, ADMIN.email, ADMIN.password)
  })

  test("chat shell loads without sending messages", async ({ page }) => {
    await page.goto("/chat")
    await expect(page.getByRole("button", { name: "New chat" })).toBeVisible()
    await expect(page.getByRole("tablist", { name: "Chat engine" })).toBeVisible()
  })
})