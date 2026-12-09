import { mkdirSync } from "node:fs"
import { join, resolve } from "node:path"
import { test as base, expect } from "@playwright/test"

const defaultStamp = new Date().toISOString().replace(/[:.]/g, "-").slice(0, 19)
const runDir =
  process.env.PW_SCREENSHOT_DIR ||
  resolve(import.meta.dirname, `../../../../docs/qa/reports/playwright-screenshots/run-${defaultStamp}`)

function screenshotRoot(): string {
  return runDir
}

export const test = base.extend({
  _screenshotAfterTest: [
    async ({ page }, use, testInfo) => {
      await use()
      const outcome =
        testInfo.status === "passed" ? "passed" : testInfo.status === "skipped" ? "skipped" : "failed"
      const dir = join(screenshotRoot(), outcome)
      mkdirSync(dir, { recursive: true })
      const safe = `${testInfo.title}`.replace(/[^\w.-]+/g, "_").slice(0, 96)
      const file = join(dir, `${safe}.png`)
      try {
        await page.screenshot({ path: file, fullPage: true })
        await testInfo.attach(`screenshot-${outcome}`, {
          path: file,
          contentType: "image/png",
        })
      } catch {
        // Page may already be closed after navigation or skip.
      }
    },
    { auto: true },
  ],
})

export { expect }
export { screenshotRoot }