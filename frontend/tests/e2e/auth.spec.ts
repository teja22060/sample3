import { test, expect } from "@playwright/test"

import { ADMIN, MEMBER, login } from "./helpers"

test.describe("@smoke auth", () => {
  test("admin signs in", async ({ page }) => {
    await login(page, ADMIN.email, ADMIN.password)
    await expect(page.getByText("Overview for Acme Inc")).toBeVisible()
  })

  test("member signs in", async ({ page }) => {
    await login(page, MEMBER.email, MEMBER.password)
    await expect(page.getByText("Overview for Acme Inc")).toBeVisible()
  })
})