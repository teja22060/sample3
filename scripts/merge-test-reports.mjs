import fs from "node:fs"
import path from "node:path"
import { fileURLToPath } from "node:url"

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), "..")
const rawDir = path.join(root, "tests", "reports", "raw")
const outDir = path.join(root, "tests", "reports", "consolidated")
fs.mkdirSync(outDir, { recursive: true })

const sources = [
  { name: "API (Newman)", file: path.join(rawDir, "newman", "junit.xml") },
  { name: "UI (Playwright)", file: path.join(rawDir, "playwright", "junit.xml") },
  { name: "UI (Selenium)", file: path.join(rawDir, "selenium", "junit.xml") },
]

function parseCounts(xml) {
  const suite = [...xml.matchAll(/<testsuite[^>]*>/g)].map((m) => m[0])
  let tests = 0
  let failures = 0
  let skipped = 0
  let time = 0
  for (const tag of suite) {
    const n = (k) => {
      const m = tag.match(new RegExp(`${k}="(\\d+)"`))
      return m ? Number(m[1]) : 0
    }
    const t = tag.match(/time="([0-9.]+)"/)
    tests += n("tests")
    failures += n("failures") + n("errors")
    skipped += n("skipped")
    time += t ? Number(t[1]) : 0
  }
  return { tests, failures, skipped, time, passed: Math.max(0, tests - failures - skipped) }
}

const rows = []
let totalTests = 0
let totalFailed = 0
let totalSkipped = 0

for (const src of sources) {
  if (!fs.existsSync(src.file)) {
    rows.push({ name: src.name, status: "missing", tests: 0, passed: 0, failed: 0, skipped: 0, time: 0 })
    continue
  }
  const xml = fs.readFileSync(src.file, "utf8")
  const counts = parseCounts(xml)
  totalTests += counts.tests
  totalFailed += counts.failures
  totalSkipped += counts.skipped
  rows.push({
    name: src.name,
    status: counts.failures > 0 ? "failed" : "passed",
    tests: counts.tests,
    passed: counts.passed,
    failed: counts.failures,
    skipped: counts.skipped,
    time: counts.time.toFixed(2),
  })
}

const mergedPieces = sources
  .filter((s) => fs.existsSync(s.file))
  .map((s) => fs.readFileSync(s.file, "utf8").replace(/<\?xml[^?]*\?>/, ""))
  .join("\n")

const mergedXml = `<?xml version="1.0" encoding="UTF-8"?>
<testsuites name="Workspace Auth Consolidated" tests="${totalTests}" failures="${totalFailed}" skipped="${totalSkipped}">
${mergedPieces}
</testsuites>
`
fs.writeFileSync(path.join(outDir, "junit-merged.xml"), mergedXml)

const htmlRows = rows
  .map(
    (r) =>
      `<tr><td>${r.name}</td><td>${r.status}</td><td>${r.tests}</td><td>${r.passed}</td><td>${r.failed}</td><td>${r.skipped}</td><td>${r.time}s</td></tr>`,
  )
  .join("\n")

const html = `<!DOCTYPE html>
<html lang="en"><head><meta charset="utf-8"/><title>Workspace Auth QA Report</title>
<style>
body{font-family:system-ui,sans-serif;margin:2rem;background:#0a0a0a;color:#eee}
table{border-collapse:collapse;width:100%;max-width:900px}
th,td{border:1px solid #333;padding:.5rem .75rem;text-align:left}
th{background:#1a1a1a}
.passed{color:#4ade80}.failed{color:#f87171}.missing{color:#fbbf24}
</style></head><body>
<h1>Workspace Auth — consolidated QA report</h1>
<p>Generated ${new Date().toISOString()}</p>
<table>
<thead><tr><th>Suite</th><th>Status</th><th>Tests</th><th>Passed</th><th>Failed</th><th>Skipped</th><th>Duration</th></tr></thead>
<tbody>${htmlRows}</tbody>
</table>
<p><strong>Total tests:</strong> ${totalTests} · <strong>Failures:</strong> ${totalFailed} · <strong>Skipped:</strong> ${totalSkipped}</p>
<p>Raw JUnit merge: <code>tests/reports/consolidated/junit-merged.xml</code></p>
<p>Playwright screenshots: <a href="../playwright-gallery/index.html">thumbnail gallery</a></p>
</body></html>`
fs.writeFileSync(path.join(outDir, "index.html"), html)

import("./generate-playwright-gallery.mjs").catch(() => {})

console.log(`Consolidated report written to ${outDir}`)
process.exit(totalFailed > 0 ? 1 : 0)