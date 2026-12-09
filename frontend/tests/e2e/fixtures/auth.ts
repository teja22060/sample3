import { expect, type Page } from "@playwright/test"

export async function clearSession(page: Page) {
  await page.goto("/login")
  await page.evaluate(() => localStorage.clear())
}

export async function login(page: Page, email: string, password: string) {
  await clearSession(page)
  await page.goto("/login")
  await page.locator("#email").fill(email)
  await page.locator("#password").fill(password)
  await page.getByRole("button", { name: "Sign in" }).click()
  await expect(page).toHaveURL(/\/dashboard/)
}

export const ADMIN = { email: "admin@example.com", password: "Test@1234" }
export const MEMBER = { email: "user@example.com", password: "Test@1234" }