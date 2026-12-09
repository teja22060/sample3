#!/usr/bin/env node
import { readFileSync, writeFileSync, existsSync } from "node:fs"
import path from "node:path"
import { buildSeleniumStandalonePage, renderSeleniumReportHtml } from "./build-selenium-report.mjs"

const outDir = process.argv[2]
if (!outDir) {
  console.error("Usage: build-qa-report.mjs <report-dir>")
  process.exit(1)
}

function junitSummary(file) {
  if (!existsSync(file)) return { tests: 0, failures: 0, skipped: 0, name: path.basename(file) }
  const xml = readFileSync(file, "utf8")
  const tests = Number(xml.match(/tests="(\d+)"/)?.[1] ?? 0)
  const failures = Number(xml.match(/failures="(\d+)"/)?.[1] ?? 0) + Number(xml.match(/errors="(\d+)"/)?.[1] ?? 0)
  const skipped = Number(xml.match(/skipped="(\d+)"/)?.[1] ?? 0)
  return { tests, failures, skipped, name: path.basename(file) }
}

const seleniumJson = path.join(outDir, "selenium", "cucumber.json")
const seleniumStandalone = path.join(outDir, "selenium", "selenium-report.html")
const seleniumScreens = "screenshots"

if (existsSync(seleniumJson)) {
  writeFileSync(
    seleniumStandalone,
    buildSeleniumStandalonePage(seleniumJson, { title: "Selenium Cucumber (UI)", screenshotsRel: seleniumScreens }),
  )
}

const rows = [
  { label: "Newman (API)", junit: path.join(outDir, "newman.junit.xml"), html: path.join(outDir, "newman.html") },
  {
    label: "Playwright (UI)",
    junit: path.join(outDir, "playwright", "playwright-junit.xml"),
    html: path.join(outDir, "playwright", "index.html"),
  },
  {
    label: "Selenium Cucumber (UI)",
    junit: path.join(outDir, "selenium", "cucumber.junit.xml"),
    html: seleniumStandalone,
  },
]

let totalTests = 0
let totalFailures = 0
let totalSkipped = 0
const trs = rows
  .map((r) => {
    const s = junitSummary(r.junit)
    totalTests += s.tests
    totalFailures += s.failures
    totalSkipped += s.skipped
    const status = s.failures > 0 ? "FAIL" : s.tests > 0 ? "PASS" : "N/A"
    const href = existsSync(r.html) ? path.relative(outDir, r.html).replace(/\\/g, "/") : "#"
    return `<tr><td>${r.label}</td><td>${status}</td><td>${s.tests}</td><td>${s.failures}</td><td>${s.skipped}</td><td><a href="${href}">detail</a></td></tr>`
  })
  .join("\n")

const seleniumInline = existsSync(seleniumJson)
  ? renderSeleniumReportHtml(seleniumJson, { title: "Selenium Cucumber (inline)", screenshotsRel: `selenium/${seleniumScreens}` })
  : "<p>Selenium JSON not found.</p>"

const html = `<!DOCTYPE html>
<html lang="en"><head><meta charset="utf-8"/><meta name="viewport" content="width=device-width,initial-scale=1"/>
<title>QA consolidated report</title>
<style>
body{font-family:system-ui,sans-serif;margin:2rem;max-width:1100px}
table{border-collapse:collapse;width:100%;margin:1rem 0}
th,td{border:1px solid #ccc;padding:.5rem;text-align:left}
h1{margin-top:0}
.nav{margin:1rem 0;padding:0;list-style:none;display:flex;flex-wrap:wrap;gap:1rem}
.nav a{color:#2563eb}
section{margin:2rem 0;padding-top:1rem;border-top:1px solid #e4e4e7}
</style>
</head><body>
<h1>QA consolidated report</h1>
<p>Run: <code>${esc(path.basename(outDir))}</code></p>
<p><strong>Total tests (JUnit):</strong> ${totalTests} &nbsp;
<strong>Failures:</strong> ${totalFailures} &nbsp;
<strong>Skipped:</strong> ${totalSkipped}</p>
<table>
<thead><tr><th>Suite</th><th>Status</th><th>Tests</th><th>Failures</th><th>Skipped</th><th>Report</th></tr></thead>
<tbody>${trs}</tbody>
</table>
<ul class="nav">
<li><a href="newman.html">Newman HTML</a></li>
<li><a href="playwright/index.html">Playwright HTML</a></li>
<li><a href="selenium/selenium-report.html">Selenium single-page report</a></li>
<li><a href="selenium/cucumber.html">Cucumber plugin HTML</a></li>
</ul>
<section id="selenium-inline">
${seleniumInline}
</section>
</body></html>`

function esc(s) {
  return String(s)
    .replace(/&/g, "&amp;")
    .replace(/</g, "&lt;")
    .replace(/>/g, "&gt;")
}

writeFileSync(path.join(outDir, "index.html"), html)
console.log(`Wrote ${path.join(outDir, "index.html")}`)
if (existsSync(seleniumStandalone)) console.log(`Wrote ${seleniumStandalone}`)