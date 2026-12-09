import { existsSync, readFileSync } from "node:fs"
import { resolve } from "node:path"
import type { APIRequestContext } from "@playwright/test"

/** Same file as backend `ROOT_DIR/.env` (repo root, not `frontend/.env`). */
export const REPO_ROOT_ENV = resolve(import.meta.dirname, "../../../../.env")

export const API_BASE = process.env.PLAYWRIGHT_API_URL || "http://127.0.0.1:8000"

/** Load OPENAI_API_KEY from repo root `.env` into the Playwright process when unset. */
export function loadRepoRootEnv(): void {
  if (!existsSync(REPO_ROOT_ENV)) return
  for (const line of readFileSync(REPO_ROOT_ENV, "utf8").split("\n")) {
    const m = line.match(/^\s*OPENAI_API_KEY\s*=\s*(.*)\s*$/)
    if (!m) continue
    const value = m[1].trim().replace(/^["']|["']$/g, "")
    if (value && !process.env.OPENAI_API_KEY) {
      process.env.OPENAI_API_KEY = value
    }
  }
}

export async function isOpenAiConfiguredOnServer(request: APIRequestContext): Promise<boolean> {
  try {
    const res = await request.get(`${API_BASE}/api/health`)
    if (!res.ok()) return false
    const body = (await res.json()) as { openai_configured?: boolean }
    return body.openai_configured === true
  } catch {
    return false
  }
}