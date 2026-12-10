import { After, Before, Status, setDefaultTimeout } from "@cucumber/cucumber"
import { mkdirSync } from "node:fs"
import { dirname, join } from "node:path"
import { fileURLToPath } from "node:url"
import { PlaywrightWorld } from "./world"

setDefaultTimeout(60_000)

const screenshotDir = join(
  dirname(fileURLToPath(import.meta.url)),
  "..",
  "..",
  "reports",
  "raw",
  "playwright",
  "screenshots",
)

function scenarioScreenshotName(pickle: { name: string }) {
  return pickle.name.replace(/[^\w.-]+/g, "_").slice(0, 120)
}

Before(async function (this: PlaywrightWorld) {
  await this.init()
})

After(async function (this: PlaywrightWorld, { pickle, result }) {
  const failed = result?.status === Status.FAILED
  const always = process.env.SCREENSHOT_ALWAYS === "1"
  if (this.page && (failed || always)) {
    mkdirSync(screenshotDir, { recursive: true })
    const stamp = new Date().toISOString().replace(/[:.]/g, "-")
    const suffix = failed ? "failure" : "step"
    const file = join(screenshotDir, `${scenarioScreenshotName(pickle)}-${stamp}-${suffix}.png`)
    await this.page.screenshot({ path: file, fullPage: true })
    console.log(`Screenshot: ${file}`)
  }
  await this.dispose()
})