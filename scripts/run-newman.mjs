#!/usr/bin/env node
import { spawnSync } from "node:child_process"
import { mkdirSync } from "node:fs"
import path from "node:path"
import { fileURLToPath } from "node:url"

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), "..")
const outDir = process.env.QA_REPORT_DIR || path.join(root, "docs/qa/reports/local")
mkdirSync(outDir, { recursive: true })

const newman = path.join(root, "node_modules", ".bin", "newman")
const args = [
  "run",
  path.join(root, "postman/Workspace_Auth_API.postman_collection.json"),
  "-e",
  path.join(root, "postman/local.postman_environment.json"),
  "--folder",
  "Smoke",
  "-r",
  "cli,htmlextra,junit",
  "--reporter-htmlextra-export",
  path.join(outDir, "newman.html"),
  "--reporter-junit-export",
  path.join(outDir, "newman.junit.xml"),
]

const r = spawnSync(newman, args, { stdio: "inherit", cwd: root })
process.exit(r.status ?? 1)