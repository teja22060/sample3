import { Given, Then, When } from "@cucumber/cucumber"
import { expect } from "@playwright/test"
import { PlaywrightWorld } from "../support/world"
import { ADMIN, MEMBER } from "../support/personas"

Given("the application UI is available", async function (this: PlaywrightWorld) {
  const res = await fetch(`${this.baseUrl}/login`, { method: "GET" }).catch(() => null)
  if (!res?.ok) {
    throw new Error(`UI not reachable at ${this.baseUrl} — start with .\\make.cmd dev`)
  }
})

Given("Newman collection {string} is configured", async function () {
  // API security scenarios run in Newman stage only.
})

Then("security requests should be executed in the API test stage", async function () {
  // No-op in Playwright.
})

async function fillLogin(this: PlaywrightWorld, email: string, password: string) {
  await this.page.goto(`${this.baseUrl}/login`)
  await this.page.getByTestId("login-email").fill(email)
  await this.page.getByTestId("login-password").fill(password)
  await this.page.getByTestId("login-submit").click()
}

When("I log in as admin", async function (this: PlaywrightWorld) {
  await fillLogin.call(this, ADMIN.email, ADMIN.password)
  await this.page.waitForURL("**/dashboard")
})

When("I log in as member", async function (this: PlaywrightWorld) {
  await fillLogin.call(this, MEMBER.email, MEMBER.password)
  await this.page.waitForURL("**/dashboard")
})

When(
  "I attempt login with email {string} and password {string}",
  async function (this: PlaywrightWorld, email: string, password: string) {
    await fillLogin.call(this, email, password)
  },
)

Then("I should be on the dashboard page", async function (this: PlaywrightWorld) {
  await expect(this.page).toHaveURL(/\/dashboard/)
  await expect(this.page.getByTestId("dashboard-heading")).toBeVisible()
})

Then("I should see the login page", async function (this: PlaywrightWorld) {
  await expect(this.page).toHaveURL(/\/login/)
  await expect(this.page.getByTestId("login-form")).toBeVisible()
})

Then("I should see login error", async function (this: PlaywrightWorld) {
  await expect(this.page.getByTestId("login-error")).toBeVisible()
})

When("I open path {string}", async function (this: PlaywrightWorld, path: string) {
  await this.page.goto(`${this.baseUrl}${path}`)
})

When("I open nav link {string}", async function (this: PlaywrightWorld, label: string) {
  await this.page.getByTestId("app-nav").getByRole("link", { name: label }).click()
})

Then("I should see nav link {string}", async function (this: PlaywrightWorld, label: string) {
  await expect(this.page.getByTestId("app-nav").getByRole("link", { name: label })).toBeVisible()
})

Then("I should not see nav link {string}", async function (this: PlaywrightWorld, label: string) {
  await expect(this.page.getByTestId("app-nav").getByRole("link", { name: label })).toHaveCount(0)
})

Then("I should see dashboard heading", async function (this: PlaywrightWorld) {
  await expect(this.page.getByTestId("dashboard-heading")).toBeVisible()
})

Then("I should see stat card {string}", async function (this: PlaywrightWorld, title: string) {
  const slug = title.toLowerCase().replace(/\s+/g, "-")
  await expect(this.page.getByTestId(`stat-card-${slug}`)).toBeVisible()
})

Then("I should see users page heading", async function (this: PlaywrightWorld) {
  await expect(this.page.getByTestId("users-heading")).toBeVisible()
})

Then("I should see members table", async function (this: PlaywrightWorld) {
  await expect(this.page.getByTestId("members-table")).toBeVisible()
})

Then("I should see workspace page heading", async function (this: PlaywrightWorld) {
  await expect(this.page.getByTestId("workspace-heading")).toBeVisible()
})

Then("I should see join code field", async function (this: PlaywrightWorld) {
  await expect(this.page.getByTestId("join-code-field")).toBeVisible()
})

Then("I should see button {string}", async function (this: PlaywrightWorld, name: string) {
  await expect(this.page.getByRole("button", { name })).toBeVisible()
})

When("I log out from the profile menu", async function (this: PlaywrightWorld) {
  await this.page.getByTestId("profile-menu").click()
  await this.page.getByTestId("logout").click()
})