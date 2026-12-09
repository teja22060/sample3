import { defineConfig, devices } from "@playwright/test"

import { loadRepoRootEnv } from "./tests/e2e/fixtures/server"

loadRepoRootEnv()

const baseURL = process.env.PLAYWRIGHT_BASE_URL || "http://127.0.0.1:5173"

export default defineConfig({
  testDir: "./tests/e2e",
  timeout: 120_000,
  expect: { timeout: 15_000 },
  fullyParallel: false,
  workers: process.env.CI ? undefined : 1,
  retries: process.env.CI ? 1 : 0,
  reporter: [
    ["list"],
    [
      "html",
      {
        outputFolder: process.env.PW_REPORT_DIR || "playwright-report",
        open: process.env.CI ? "never" : "on-failure",
      },
    ],
    ["junit", { outputFile: process.env.PW_JUNIT || "playwright-junit.xml" }],
  ],
  use: {
    ...devices["Desktop Chrome"],
    baseURL,
    /** Headless in CI; locally show Chromium unless PW_HEADLESS=1 */
    headless: process.env.CI ? true : process.env.PW_HEADLESS === "1",
    trace: "on-first-retry",
    screenshot: "on",
    video: "retain-on-failure",
  },
  webServer: process.env.PW_SKIP_WEBSERVER
    ? undefined
    : {
        command: "npm run dev -- --host 127.0.0.1 --port 5173",
        url: baseURL,
        reuseExistingServer: true,
        timeout: 120_000,
      },
})