import { expect, type Page } from "@playwright/test"

export const ADMIN = { email: "admin@example.com", password: "Test@1234" }
export const MEMBER = { email: "user@example.com", password: "Test@1234" }

export async function login(page: Page, email: string, password: string) {
  await page.goto("/login")
  await page.getByLabel("Email").fill(email)
  await page.getByLabel("Password").fill(password)
  await page.getByRole("button", { name: "Sign in" }).click()
  await expect(page.getByRole("heading", { name: "Dashboard" })).toBeVisible()
}