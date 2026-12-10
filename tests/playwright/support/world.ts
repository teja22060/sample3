import { setWorldConstructor, World, IWorldOptions } from "@cucumber/cucumber"
import { Browser, BrowserContext, chromium, Page } from "@playwright/test"

export class PlaywrightWorld extends World {
  browser!: Browser
  context!: BrowserContext
  page!: Page
  baseUrl: string

  constructor(options: IWorldOptions) {
    super(options)
    this.baseUrl = (options.parameters.baseUrl as string) || "http://localhost:5173"
  }

  async init() {
    this.browser = await chromium.launch({ headless: process.env.HEADED !== "1" })
    this.context = await this.browser.newContext()
    this.page = await this.context.newPage()
  }

  async dispose() {
    await this.context?.close()
    await this.browser?.close()
  }
}

setWorldConstructor(PlaywrightWorld)