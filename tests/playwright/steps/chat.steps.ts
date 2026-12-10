import { Then, When } from "@cucumber/cucumber"
import { expect } from "@playwright/test"
import { PlaywrightWorld } from "../support/world"

When("I start a new chat", async function (this: PlaywrightWorld) {
  await this.page.getByTestId("new-chat").click()
  await expect(this.page.getByTestId("chat-composer")).toBeVisible()
})

Then("I should see chat composer", async function (this: PlaywrightWorld) {
  await expect(this.page.getByTestId("chat-composer")).toBeVisible()
})

When("I rename the active conversation to {string}", async function (this: PlaywrightWorld, title: string) {
  const item = this.page.getByTestId("conversation-item").first()
  await item.hover()
  await this.page.getByRole("button", { name: "Rename" }).first().click()
  await this.page.getByRole("textbox").first().fill(title)
  await this.page.getByRole("button", { name: "Save title" }).click()
})

Then("the conversation list should contain {string}", async function (this: PlaywrightWorld, title: string) {
  await expect(this.page.locator(`[data-conversation-title="${title}"]`)).toBeVisible()
})

When("I delete the active conversation", async function (this: PlaywrightWorld) {
  this.page.once("dialog", (d) => d.accept())
  await this.page.getByTestId("conversation-item").first().hover()
  await this.page.getByRole("button", { name: "Delete" }).first().click()
})

Then("I should see chat empty state", async function (this: PlaywrightWorld) {
  await expect(this.page.getByTestId("chat-empty")).toBeVisible()
})

When("I send chat message {string}", async function (this: PlaywrightWorld, message: string) {
  await this.page.getByTestId("chat-composer").fill(message)
  await this.page.getByTestId("chat-send").click()
})

Then("I should see assistant reply in chat", async function (this: PlaywrightWorld) {
  await expect(this.page.getByTestId("assistant-reply").first()).toBeVisible({ timeout: 90_000 })
})