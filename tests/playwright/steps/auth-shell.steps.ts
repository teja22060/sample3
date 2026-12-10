import { Then, When } from "@cucumber/cucumber"
import { expect } from "@playwright/test"
import { PlaywrightWorld } from "../support/world"

When("I register with unique email and workspace {string}", async function (this: PlaywrightWorld, ws: string) {
  const email = `qa_${Date.now()}@example.com`
  await this.page.goto(`${this.baseUrl}/register`)
  await this.page.getByTestId("register-full-name").fill("QA User")
  await this.page.getByTestId("register-email").fill(email)
  await this.page.getByTestId("register-password").fill("Test@1234")
  await this.page.getByTestId("register-workspace").fill(ws)
  await this.page.getByTestId("register-submit").click()
  await this.page.waitForURL("**/dashboard")
})

When(
  "I register with email {string} and password {string} and name {string}",
  async function (this: PlaywrightWorld, email: string, password: string, name: string) {
    await this.page.goto(`${this.baseUrl}/register`)
    await this.page.getByTestId("register-full-name").fill(name)
    await this.page.getByTestId("register-email").fill(email)
    await this.page.getByTestId("register-password").fill(password)
    await this.page.getByTestId("register-submit").click()
  },
)

Then("I should see register error", async function (this: PlaywrightWorld) {
  await expect(this.page.getByTestId("register-error")).toBeVisible()
})

When("I create workspace {string}", async function (this: PlaywrightWorld, name: string) {
  await this.page.getByTestId("create-workspace-input").fill(name)
  await this.page.getByRole("button", { name: "Create workspace" }).click()
})

When("I attempt to join workspace with code {string}", async function (this: PlaywrightWorld, code: string) {
  await this.page.getByTestId("join-code-input").fill(code)
  await this.page.getByTestId("join-workspace-submit").click()
})

Then("I should see workspace shell error", async function (this: PlaywrightWorld) {
  await expect(this.page.getByTestId("shell-error")).toBeVisible()
})