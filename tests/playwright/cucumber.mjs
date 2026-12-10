const requiresOpenAi = Boolean(process.env.OPENAI_API_KEY)
const defaultTags = requiresOpenAi ? "not @api-only" : "not @requires-openai and not @api-only"

export default {
  paths: ["../bdd/features/**/*.feature"],
  import: ["./support/**/*.ts", "./steps/**/*.ts"],
  format: [
    "@cucumber/pretty-formatter",
    `junit:../reports/raw/playwright/junit.xml`,
  ],
  formatOptions: {
    junit: { suiteName: "UI (Playwright)" },
  },
  tags: process.env.CUCUMBER_TAGS || defaultTags,
  worldParameters: {
    baseUrl: process.env.UI_BASE_URL || "http://localhost:5173",
  },
}