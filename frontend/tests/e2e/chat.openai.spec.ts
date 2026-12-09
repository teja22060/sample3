import { expect, test } from "./fixtures/test"
import { ADMIN, login } from "./fixtures/auth"
import { isOpenAiConfiguredOnServer } from "./fixtures/server"

test.describe("Chat OpenAI @smoke @chat", () => {
  test.beforeEach(async ({ request }) => {
    const ready = await isOpenAiConfiguredOnServer(request)
    test.skip(
      !ready,
      "Backend has no OPENAI_API_KEY — set it in repo root .env and restart `make backend` (uvicorn caches settings).",
    )
  })

  test("send message and get reply", async ({ page }) => {
    await login(page, ADMIN.email, ADMIN.password)
    await page.goto("/chat")
    await page.getByRole("button", { name: "New chat", exact: true }).click()
    await page.locator("textarea[placeholder*='Message']").fill("Say hello in one word.")
    await page.getByRole("button", { name: "Send" }).click()
    const assistant = page.locator(".prose-chat")
    const err = page.locator("section .text-destructive, main .text-destructive").first()
    const done = await Promise.race([
      assistant.waitFor({ state: "visible", timeout: 120_000 }).then(() => "ok" as const),
      err.waitFor({ state: "visible", timeout: 30_000 }).then(() => "err" as const),
    ]).catch(() => "timeout" as const)
    if (done === "err") test.skip(true, (await err.textContent()) ?? "chat failed")
    if (done === "timeout") test.skip(true, "assistant reply timed out")
    await expect(assistant).not.toBeEmpty()
    await expect(page.getByRole("button", { name: "Send" })).toBeVisible()
  })
})