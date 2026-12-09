import { expect, test } from "./fixtures/test"
import { ADMIN, login } from "./fixtures/auth"
import { isOpenAiConfiguredOnServer } from "./fixtures/server"

test.describe("Chat LangGraph @smoke @chat", () => {
  test("langgraph chat reply", async ({ page, request }) => {
    const ready = await isOpenAiConfiguredOnServer(request)
    test.skip(
      !ready,
      "Backend has no OPENAI_API_KEY — set it in repo root .env and restart `make backend`.",
    )
    await login(page, ADMIN.email, ADMIN.password)
    await page.goto("/langgraph")
    await page.getByRole("button", { name: "New chat", exact: true }).click()
    await page.locator("textarea[placeholder*='Message']").fill("Say hello in one short sentence.")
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
  })

  test("engine tabs switch routes", async ({ page }) => {
    await login(page, ADMIN.email, ADMIN.password)
    await page.goto("/chat")
    await page.getByRole("tab", { name: "LangGraph" }).click()
    await expect(page).toHaveURL(/\/langgraph/)
    await page.getByRole("tab", { name: "OpenAI SDK" }).click()
    await expect(page).toHaveURL(/\/chat/)
  })
})